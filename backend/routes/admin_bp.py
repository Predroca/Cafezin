from datetime import date
from functools import wraps

from flask import Blueprint, request
from flask_jwt_extended import jwt_required, get_jwt
from sqlalchemy import func, or_
from sqlalchemy.exc import SQLAlchemyError

from extensions import db
from models.usuario import Usuario
from models.loja import Loja
from models.pedido import Pedido
from models.produto import Produto
from models.categoria import Categoria
from models.avaliacao_produto import AvaliacaoProduto

admin_bp = Blueprint("admin", __name__)

@admin_bp.errorhandler(SQLAlchemyError)
def erro_banco(erro):
    db.session.rollback()
    return {"error": f"erro ao acessar o banco de dados: {erro}"}, 500


def admin_required(fn):
    @wraps(fn)
    @jwt_required()
    def wrapper(*args, **kwargs):
        if get_jwt().get("tipo_usuario") != "Admin":
            return {"error": "acesso restrito a administradores"}, 403
        return fn(*args, **kwargs)
    return wrapper


def _paginacao():
    limite = min(request.args.get("limite", default=20, type=int), 100)
    offset = max(request.args.get("offset", default=0, type=int), 0)
    return limite, offset


@admin_bp.route("/admin/dashboard", methods=["GET"])
@admin_required
def dashboard():
    hoje = date.today()

    pedidos_hoje = Pedido.query.filter(
        Pedido.status != "Cancelado",
        func.date(Pedido.data_pedido) == hoje,
    )

    return {
        "pedidos_hoje": pedidos_hoje.count(),
        "faturado_hoje": float(
            pedidos_hoje.with_entities(func.sum(Pedido.valor_total)).scalar() or 0
        ),
        "compradores_cadastrados": Usuario.query.filter_by(tipo_usuario="Comprador").count(),
        "lojas_cadastradas": Loja.query.count(),
    }

@admin_bp.route("/admin/usuarios", methods=["GET"])
@admin_required
def listar_usuarios():
    tipo = request.args.get("tipo")
    busca = request.args.get("busca")
    limite, offset = _paginacao()

    query = Usuario.query
    if tipo:
        query = query.filter(Usuario.tipo_usuario == tipo)
    if busca:
        termo = f"%{busca}%"
        query = query.filter(or_(Usuario.nome.ilike(termo), Usuario.email.ilike(termo)))

    total = query.count()
    usuarios = query.order_by(Usuario.nome).limit(limite).offset(offset).all()

    return {
        "total": total,
        "usuarios": [
            {
                "cod_usuario": u.cod_usuario,
                "nome": u.nome,
                "email": u.email,
                "tipo_usuario": u.tipo_usuario,
                "telefone": u.telefone,
            }
            for u in usuarios
        ],
    }


@admin_bp.route("/admin/usuarios/<int:cod_usuario>", methods=["GET"])
@admin_required
def detalhe_usuario(cod_usuario):
    u = Usuario.query.get_or_404(cod_usuario)

    return {
        "cod_usuario": u.cod_usuario,
        "nome": u.nome,
        "email": u.email,
        "tipo_usuario": u.tipo_usuario,
        "telefone": u.telefone,
        "foto_url": u.foto_url,
    }

@admin_bp.route("/admin/lojas", methods=["GET"])
@admin_required
def listar_lojas():
    limite, offset = _paginacao()

    query = Loja.query.join(Usuario, Loja.cod_usuario == Usuario.cod_usuario)
    total = query.count()
    lojas = query.order_by(Usuario.nome).limit(limite).offset(offset).all()

    return {
        "total": total,
        "lojas": [
            {
                "cod_loja": l.cod_loja,
                "nome": l.usuario.nome,
                "cnpj": l.cnpj,
                "cidade": l.endereco.cidade,
                "estado": l.endereco.estado,
                "total_produtos": len(l.produtos),
            }
            for l in lojas
        ],
    }

@admin_bp.route("/admin/pedidos", methods=["GET"])
@admin_required
def listar_pedidos():
    status = request.args.get("status")
    cod_loja = request.args.get("cod_loja", type=int)
    limite, offset = _paginacao()

    query = Pedido.query
    if status:
        query = query.filter(Pedido.status == status)
    if cod_loja:
        query = query.filter(Pedido.cod_loja == cod_loja)

    total = query.count()
    pedidos = query.order_by(Pedido.data_pedido.desc()).limit(limite).offset(offset).all()

    return {
        "total": total,
        "pedidos": [
            {
                "cod_pedido": p.cod_pedido,
                "status": p.status,
                "data_pedido": p.data_pedido.isoformat(),
                "valor_total": float(p.valor_total),
                "comprador": p.comprador.usuario.nome,
                "loja": p.loja.usuario.nome,
            }
            for p in pedidos
        ],
    }


@admin_bp.route("/admin/pedidos/<int:cod_pedido>/cancelar", methods=["PATCH"])
@admin_required
def cancelar_pedido(cod_pedido):
    pedido = Pedido.query.get_or_404(cod_pedido)

    if pedido.status in ("Entregue", "Cancelado"):
        return {"error": f"pedido já está '{pedido.status}' e não pode ser cancelado"}, 409

    pedido.status = "Cancelado"
    db.session.commit()

    return {"cod_pedido": pedido.cod_pedido, "status": pedido.status}


@admin_bp.route("/admin/categorias", methods=["POST"])
@admin_required
def criar_categoria():
    dados = request.get_json() or {}
    nome = (dados.get("nome_categoria") or "").strip()

    if not nome:
        return {"error": "nome_categoria é obrigatório"}, 400
    if Categoria.query.filter(func.lower(Categoria.nome_categoria) == nome.lower()).first():
        return {"error": "já existe uma categoria com esse nome"}, 409

    categoria = Categoria(nome_categoria=nome)
    db.session.add(categoria)
    db.session.commit()

    return {"message": "categoria criada", "cod_categoria": categoria.cod_categoria}, 201


@admin_bp.route("/admin/categorias/<int:cod_categoria>", methods=["PATCH"])
@admin_required
def editar_categoria(cod_categoria):
    categoria = Categoria.query.get_or_404(cod_categoria)
    dados = request.get_json() or {}
    nome = (dados.get("nome_categoria") or "").strip()

    if not nome:
        return {"error": "nome_categoria é obrigatório"}, 400

    repetida = Categoria.query.filter(
        func.lower(Categoria.nome_categoria) == nome.lower(),
        Categoria.cod_categoria != cod_categoria,
    ).first()
    if repetida:
        return {"error": "já existe uma categoria com esse nome"}, 409

    categoria.nome_categoria = nome
    db.session.commit()

    return {"cod_categoria": categoria.cod_categoria, "nome_categoria": categoria.nome_categoria}


@admin_bp.route("/admin/categorias/<int:cod_categoria>", methods=["DELETE"])
@admin_required
def deletar_categoria(cod_categoria):
    categoria = Categoria.query.get_or_404(cod_categoria)

    if Produto.query.filter_by(cod_categoria=cod_categoria).count() > 0:
        return {"error": "categoria possui produtos e não pode ser removida"}, 409

    db.session.delete(categoria)
    db.session.commit()

    return {"message": "categoria removida"}


# ---------------------------------------------------------------- avaliações
@admin_bp.route("/admin/avaliacoes/produto", methods=["GET"])
@admin_required
def listar_avaliacoes_produto():
    limite, offset = _paginacao()

    query = AvaliacaoProduto.query
    total = query.count()
    avaliacoes = (
        query.order_by(AvaliacaoProduto.data.desc(), AvaliacaoProduto.horario.desc())
        .limit(limite)
        .offset(offset)
        .all()
    )

    return {
        "total": total,
        "avaliacoes": [
            {
                "cod_avaliacao_produto": a.cod_avaliacao_produto,
                "produto": a.produto.nome,
                "comprador": a.comprador.usuario.nome,
                "nota": a.nota,
                "descricao": a.descricao,
                "data": a.data.isoformat() if a.data else None,
            }
            for a in avaliacoes
        ],
    }


@admin_bp.route("/admin/avaliacoes/produto/<int:cod_avaliacao>", methods=["DELETE"])
@admin_required
def remover_avaliacao_produto(cod_avaliacao):
    avaliacao = AvaliacaoProduto.query.get_or_404(cod_avaliacao)
    db.session.delete(avaliacao)
    db.session.commit()

    return {"message": "avaliação removida"}
