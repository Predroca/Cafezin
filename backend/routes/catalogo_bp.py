from datetime import datetime
from sqlalchemy import func, exists, or_, and_

from sqlalchemy import func
from flask import Blueprint, request
from flask_jwt_extended import jwt_required, get_jwt_identity
from sqlalchemy.exc import SQLAlchemyError
from extensions import db

from models.produto import Produto
from models.loja import Loja
from models.usuario import Usuario
from models.pagamento import Pagamento
from models.pedido import Pedido
from models.categoria import Categoria
from models.item_pedido import ItemPedido
from models.produto_popularidade import ProdutoPopularidade
from models.avaliacao_produto import AvaliacaoProduto
from models.avaliacao_loja import AvaliacaoLoja
from models.loja_popularidade import LojaPopularidade
from models.comprador import Comprador


catalogo_bp = Blueprint("catalogo", __name__)

VALOR_FRETE_PADRAO = 5.00
FRETE_GRATIS_A_PARTIR_DE = 25.00
FORMAS_PAGAMENTO = ["PIX", "Boleto", "Cartão", "Dinheiro", "Transferência"]


@catalogo_bp.errorhandler(SQLAlchemyError)
def erro_banco(erro):
    """Qualquer erro do SQLAlchemy (conexão, query, etc.) cai aqui."""
    db.session.rollback()
    return {"error": f"erro ao acessar o banco de dados: {erro}"}, 500

@catalogo_bp.route("/lojas/<int:cod_loja>/avaliacoes", methods=["GET"])
def avaliacoes_da_loja(cod_loja):
    if db.session.get(Loja, cod_loja) is None:
        return {"error": "loja não encontrada"}, 404

    limite, offset = _paginacao(padrao=50, maximo=50)

    linhas = (
        db.session.query(Usuario.nome, AvaliacaoLoja)
        .select_from(AvaliacaoLoja)
        .join(Pedido, Pedido.cod_pedido == AvaliacaoLoja.cod_pedido)
        .join(Comprador, Comprador.cod_comprador == Pedido.cod_comprador)
        .join(Usuario, Usuario.cod_usuario == Comprador.cod_usuario)
        .filter(Pedido.cod_loja == cod_loja)
        .order_by(AvaliacaoLoja.data.desc(), AvaliacaoLoja.horario.desc())
        .limit(limite)
        .offset(offset)
        .all()
    )

    return {"avaliacoes": [_avaliacao_json(nome, a) for nome, a in linhas]}
    
@catalogo_bp.route("/produtos", methods=["GET"])
def catalogo():
    cod_categoria = request.args.get("categoria", type=int)

    query = (
        Produto.query.join(Produto.loja)
        .join(Loja.usuario)
        .filter(Produto.disponibilidade.is_(True))
    )

    if cod_categoria:
        query = query.filter(Produto.cod_categoria == cod_categoria)

    produtos = query.order_by(Usuario.nome, Produto.nome).all()

    return {
        "produtos": [
            {
                "cod_produto": p.cod_produto,
                "nome": p.nome,
                "preco": float(p.preco),
                "loja": p.loja.usuario.nome,
                "cod_categoria": p.cod_categoria,
                "foto_url": p.foto_url,
            }
            for p in produtos
        ]
    }


@catalogo_bp.route("/lojas", methods=["GET"])
def catalogo_lojas():

    lojas = ( db.session.query (
            Loja,
            Usuario.nome,
            func.avg(AvaliacaoLoja.nota).label("nota_media"),
            func.count(AvaliacaoLoja.cod_avaliacao_loja).label("total_avaliacoes"),
        ).join(Usuario, Loja.cod_usuario == Usuario.cod_usuario)
        .outerjoin(Pedido, Pedido.cod_loja == Loja.cod_loja)
        .outerjoin(AvaliacaoLoja, Pedido.cod_pedido == AvaliacaoLoja.cod_pedido)
        .group_by(Loja.cod_loja, Usuario.nome)
        .all()
    )


    mostrar_lojas = []
    for loja, nome, nota_media, total_avaliacoes in lojas:
        loja_map = {
            "cod_loja": loja.cod_loja,
            "nome": nome,
            "nota_media": round(float(nota_media or 0), 1),
            "total_avaliacoes": total_avaliacoes,
        }

        mostrar_lojas.append(loja_map)

    return {"lojas": mostrar_lojas}


@catalogo_bp.route("/produtos/<int:cod_produto>", methods=["GET"])
def produto_detalhe(cod_produto):
    produto = Produto.query.get_or_404(cod_produto)

    notas = [a.nota for a in produto.avaliacoes if a.nota is not None]
    media_avaliacao = round(sum(notas) / len(notas), 1) if notas else None

    return {
        "cod_produto": produto.cod_produto,
        "nome": produto.nome,
        "descricao": produto.descricao,
        "preco": float(produto.preco),
        "loja": produto.loja.usuario.nome,
        "media_avaliacao": media_avaliacao,
        "total_avaliacoes": len(notas),
        "foto_url" : produto.foto_url,
        "disponibilidade" : produto.disponibilidade,
        "cod_loja" : produto.loja.cod_loja,
        "cod_categoria" : produto.cod_categoria
    }


@catalogo_bp.route("/pedidos", methods=["POST"])
@jwt_required()
def criar_pedido():
    # Formato enviado pelo front (pagamentoItens.js):
    # { "itens": [{"cod_produto": 1, "quantidade": 2}], "cod_endereco": 5, "forma_pagamento": "PIX" }
    dados = request.get_json(silent=True) or {}

    itens = dados.get("itens")
    cod_endereco = dados.get("cod_endereco")
    forma_pagamento = dados.get("forma_pagamento")

    if forma_pagamento not in FORMAS_PAGAMENTO:
        return {"error": "forma de pagamento inválida"}, 400

    if not isinstance(itens, list) or not itens:
        return {"error": "pedido sem itens"}, 400

    # comprador vem do token (e não do body)
    comprador = Comprador.query.filter_by(cod_usuario=int(get_jwt_identity())).first()
    if comprador is None:
        return {"error": "apenas compradores podem fazer pedidos"}, 403

    linhas = []
    cod_loja = None
    subtotal = 0.0

    for it in itens:
        try:
            cod_produto = int(it.get("cod_produto"))
            quantidade = int(it.get("quantidade", 1))
        except (TypeError, ValueError, AttributeError):
            return {"error": "item inválido"}, 400

        if not 1 <= quantidade <= 20:
            return {"error": "quantidade deve ser entre 1 e 20"}, 400

        produto = db.session.get(Produto, cod_produto)
        if produto is None or not produto.disponibilidade:
            return {"error": f"produto {cod_produto} indisponível no momento"}, 409

        if cod_loja is not None and produto.cod_loja != cod_loja:
            return {"error": "o pedido só pode ter produtos de uma loja"}, 400

        cod_loja = produto.cod_loja
        subtotal += float(produto.preco) * quantidade
        linhas.append((produto, quantidade))

    frete = 0.0 if subtotal >= FRETE_GRATIS_A_PARTIR_DE else VALOR_FRETE_PADRAO
    valor_total = round(subtotal + frete, 2)
    agora = datetime.now()

    pagamento = Pagamento(tipo=forma_pagamento, data=agora)
    db.session.add(pagamento)
    db.session.flush()

    pedido = Pedido(
        data_pedido=agora,
        valor_frete=frete,
        valor_total=valor_total,
        status="Pendente",
        cod_comprador=comprador.cod_comprador,
        cod_loja=cod_loja,
        cod_end_entrega=cod_endereco,
        cod_pagamento=pagamento.cod_pagamento,
    )
    db.session.add(pedido)
    db.session.flush()

    for produto, quantidade in linhas:
        db.session.add(ItemPedido(
            quantidade=quantidade,
            preco_unitario=produto.preco,
            cod_pedido=pedido.cod_pedido,
            cod_produto=produto.cod_produto,
        ))

    db.session.commit()

    return {
        "message": "pedido criado",
        "cod_pedido": pedido.cod_pedido,
        "valor_total": valor_total,
    }, 201


@catalogo_bp.route("/pedidos/<int:cod_pedido>", methods=["GET"])
def pedido_confirmacao(cod_pedido):
    pedido = Pedido.query.get_or_404(cod_pedido)

    return {
        "cod_pedido": pedido.cod_pedido,
        "status": pedido.status,
        "valor_total": float(pedido.valor_total),
        "valor_frete": float(pedido.valor_frete),
        "itens": [
            {
                "produto": item.produto.nome,
                "quantidade": item.quantidade,
                "preco_unitario": float(item.preco_unitario),
            }
            for item in pedido.itens
        ],
    }


NOTA_MINIMA = 3

@catalogo_bp.route("/produtos/populares", methods=["GET"])
def produtos_populares():
    limite = request.args.get("limite", default=10, type=int)

    resultados = (
        db.session.query(Produto, ProdutoPopularidade.total_vendido)
        .join(ProdutoPopularidade, Produto.cod_produto == ProdutoPopularidade.cod_produto)
        .join(AvaliacaoProduto, Produto.cod_produto == AvaliacaoProduto.cod_produto)
        .filter(Produto.disponibilidade.is_(True))
        .group_by(Produto.cod_produto, ProdutoPopularidade.total_vendido)
        .having(func.avg(AvaliacaoProduto.nota) >= NOTA_MINIMA)
        .order_by(ProdutoPopularidade.total_vendido.desc())
        .limit(limite)
        .all()
    )

    return {
        "produtos": [
            {
                "cod_produto": p.cod_produto,
                "nome": p.nome,
                "preco": float(p.preco),
                "total_vendido": total_vendido,
                "foto_url": p.foto_url,
                "cod_loja": p.cod_loja,
                "loja": p.loja.usuario.nome,

            }
            for p, total_vendido in resultados
        ]
    }


NOTA_MINIMA = 3
LIMITE_PRODUTOS_POR_LOJA = 6

@catalogo_bp.route("/lojas/populares", methods=["GET"])
def lojas_populares():
    limite = request.args.get("limite", default=3, type=int)
    offset = request.args.get("offset", default=0, type=int)
    incluir_produtos = request.args.get("incluir_produtos", default="true") == "true"

    resultados = (
        db.session.query(
            Loja,
            Usuario.nome,
            LojaPopularidade.total_vendido,
            func.avg(AvaliacaoLoja.nota).label("nota_media"),
            func.count(AvaliacaoLoja.cod_avaliacao_loja).label("total_avaliacoes"),
        )
        .join(Usuario, Loja.cod_usuario == Usuario.cod_usuario)
        .join(LojaPopularidade, Loja.cod_loja == LojaPopularidade.cod_loja)
        .join(Pedido, Loja.cod_loja == Pedido.cod_loja)
        .join(AvaliacaoLoja, Pedido.cod_pedido == AvaliacaoLoja.cod_pedido)
        .group_by(Loja.cod_loja, Usuario.nome, LojaPopularidade.total_vendido)
        .having(func.avg(AvaliacaoLoja.nota) >= NOTA_MINIMA)
        .order_by(LojaPopularidade.total_vendido.desc())
        .limit(limite)
        .offset(offset)
        .all()
    )

    lojas_json = []
    for loja, nome, total_vendido, nota_media, total_avaliacoes in resultados:
        loja_dict = {
            "cod_loja": loja.cod_loja,
            "nome": nome,
            "foto_url": loja.usuario.foto_url,
            "total_vendido": total_vendido,
            "nota_media": round(float(nota_media), 1),
            "total_avaliacoes": total_avaliacoes,
        }

        if incluir_produtos:
            produtos = (
                Produto.query.filter_by(cod_loja=loja.cod_loja, disponibilidade=True)
                .limit(LIMITE_PRODUTOS_POR_LOJA)
                .all()
            )
            loja_dict["produtos"] = [
                {
                    "cod_produto": p.cod_produto,
                    "nome": p.nome,
                    "preco": float(p.preco),
                    "foto_url": p.foto_url,
                }
                for p in produtos
            ]

        lojas_json.append(loja_dict)

    return {"lojas": lojas_json}

@catalogo_bp.route("/categorias/<int:cod_categoria>/lojas", methods=["GET"])
def lojas_da_categoria(cod_categoria):
    categoria = db.session.get(Categoria, cod_categoria)
    if categoria is None:
        return {"error" : "categoria não encontrada"}, 404
    
    linhas = (
        db.session.query(Produto, Loja, Usuario)
        .join(Loja, Loja.cod_loja == Produto.cod_loja)
        .join(Usuario, Usuario.cod_usuario == Loja.cod_usuario)
        .filter(
            Produto.cod_categoria == cod_categoria,
            Produto.disponibilidade.is_(True),
        )
        .order_by(Produto.nome)
        .all()
    )

    lojas = {}

    for produto, loja, usuario in linhas:
        entrada = lojas.setdefault(loja.cod_loja, {
            "cod_loja" : loja.cod_loja,
            "nome" : usuario.nome,
            "foto_url" : usuario.foto_url,
            "produtos" : [],
        })
        entrada["produtos"].append({
            "cod_produto" : produto.cod_produto,
            "nome" : produto.nome,
            "preco" : float(produto.preco),
            "foto_url" : produto.foto_url,
        })

    return {"categoria" : categoria.nome_categoria, "lojas" : list(lojas.values())}

def _loja_aberta(loja):
    if not loja.horario_abertura or not loja.horario_fecha:
        return None
    agora = datetime.now().time()
    if loja.horario_abertura <= loja.horario_fecha:
        return loja.horario_abertura <= agora <= loja.horario_fecha
    return agora >= loja.horario_abertura or agora <= loja.horario_fecha


@catalogo_bp.route("/lojas/<int:cod_loja>/cardapio", methods=["GET"])
def cardapio_da_loja(cod_loja):
    loja = db.session.get(Loja, cod_loja)
    if loja is None:
        return {"error": "loja não encontrada"}, 404

    nota_media, total_avaliacoes = (
        db.session.query(
            func.avg(AvaliacaoLoja.nota),
            func.count(AvaliacaoLoja.cod_avaliacao_loja),
        )
        .join(Pedido, Pedido.cod_pedido == AvaliacaoLoja.cod_pedido)
        .filter(Pedido.cod_loja == cod_loja)
        .one()
    )

    linhas = (
        db.session.query(Produto, Categoria.nome_categoria)
        .outerjoin(Categoria, Categoria.cod_categoria == Produto.cod_categoria)
        .filter(Produto.cod_loja == cod_loja, Produto.disponibilidade.is_(True))
        .order_by(Categoria.nome_categoria, Produto.nome)
        .all()
    )

    return {
        "cod_loja": loja.cod_loja,
        "nome": loja.usuario.nome,
        "foto_url": loja.usuario.foto_url,
        "horario_abertura": loja.horario_abertura.strftime("%H:%M") if loja.horario_abertura else None,
        "horario_fecha": loja.horario_fecha.strftime("%H:%M") if loja.horario_fecha else None,
        "aberta": _loja_aberta(loja),
        "nota_media": round(float(nota_media), 1) if nota_media is not None else None,
        "total_avaliacoes": total_avaliacoes,
        "produtos": [
            {
                "cod_produto": p.cod_produto,
                "nome": p.nome,
                "descricao": p.descricao,
                "preco": float(p.preco),
                "foto_url": p.foto_url,
                "categoria": nome_categoria,
            }
            for p, nome_categoria in linhas
        ],
    }

@catalogo_bp.route("/categorias", methods=["GET"])
def listar_categorias():
    categorias = Categoria.query.order_by(Categoria.nome_categoria).all()

    return {
        "categorias": [
            {
                "cod_categoria": c.cod_categoria,
                "nome": c.nome_categoria,
            }
            for c in categorias
        ]
    }

def _nome_publico(nome):
    """'Mariana Souza Lima' -> 'Mariana L.' (não expõe o nome completo)."""
    partes = (nome or "").split()
    if not partes:
        return "Cliente"
    if len(partes) == 1:
        return partes[0]
    return f"{partes[0]} {partes[-1][0]}."


def _paginacao(padrao, maximo):
    limite = request.args.get("limite", default=padrao, type=int)
    offset = request.args.get("offset", default=0, type=int)
    return max(1, min(limite, maximo)), max(0, offset)


def _avaliacao_json(nome, a):
    return {
        "comprador": _nome_publico(nome),
        "data": a.data.isoformat() if a.data else None,
        "nota": a.nota,
        "descricao": a.descricao,
    }



@catalogo_bp.route("/produtos/<int:cod_produto>/avaliacoes", methods=["GET"])
def avaliacoes_do_produto(cod_produto):
    if db.session.get(Produto, cod_produto) is None:
        return {"error": "produto não encontrado"}, 404

    limite, offset = _paginacao(padrao=10, maximo=50)

    media, total = (
        db.session.query(
            func.avg(AvaliacaoProduto.nota),
            func.count(AvaliacaoProduto.nota),
        )
        .filter(AvaliacaoProduto.cod_produto == cod_produto)
        .one()
    )

    linhas = (
        db.session.query(Usuario.nome, AvaliacaoProduto)
        .select_from(AvaliacaoProduto)
        .join(Comprador, Comprador.cod_comprador == AvaliacaoProduto.cod_comprador)
        .join(Usuario, Usuario.cod_usuario == Comprador.cod_usuario)
        .filter(AvaliacaoProduto.cod_produto == cod_produto)
        .order_by(AvaliacaoProduto.data.desc(), AvaliacaoProduto.horario.desc())
        .limit(limite)
        .offset(offset)
        .all()
    )

    return {
        "media_avaliacao": round(float(media), 1) if media is not None else None,
        "total_avaliacoes": total,
        "avaliacoes": [_avaliacao_json(nome, a) for nome, a in linhas],
    }

@catalogo_bp.route("/lojas/<int:cod_loja>/produtos", methods=["GET"])
def produtos_da_loja(cod_loja):
    loja = db.session.get(Loja, cod_loja)
    if loja is None:
        return {"error": "loja não encontrada"}, 404

    limite = request.args.get("limite", default=4, type=int)
    limite = max(1, min(limite, 20))
    excluir = request.args.get("excluir", type=int)

    query = Produto.query.filter(
        Produto.cod_loja == cod_loja,
        Produto.disponibilidade.is_(True),
    )
    if excluir:
        query = query.filter(Produto.cod_produto != excluir)

    produtos = query.order_by(Produto.nome).limit(limite).all()

    return {
        "cod_loja": loja.cod_loja,
        "loja": loja.usuario.nome,
        "produtos": [
            {
                "cod_produto": p.cod_produto,
                "nome": p.nome,
                "preco": float(p.preco),
                "foto_url": p.foto_url,
            }
            for p in produtos
        ],
    }

ORDENACAO_LOJAS = {"nome", "nota", "populares"}
ORDENACAO_ITENS = {"nome", "preco_asc", "preco_desc", "populares"}


def _ler_busca():
    q = (request.args.get("q") or "").strip()[:100]
    categorias = request.args.getlist("categoria", type=int)
    limite, offset = _paginacao(padrao=20, maximo=50)
    return q, categorias, limite, offset


def _aberta_agora_sql():
    """Mesma regra do _loja_aberta, mas como condição SQL (horário atual do servidor)."""
    agora = datetime.now().time()
    return or_(
        and_(
            Loja.horario_abertura <= Loja.horario_fecha,
            Loja.horario_abertura <= agora,
            agora <= Loja.horario_fecha,
        ),
        and_(
            Loja.horario_abertura > Loja.horario_fecha,
            or_(agora >= Loja.horario_abertura, agora <= Loja.horario_fecha),
        ),
    )


@catalogo_bp.route("/pesquisa/lojas", methods=["GET"])
def pesquisar_lojas():
    q, categorias, limite, offset = _ler_busca()

    ordenar = request.args.get("ordenar", "nome")
    if ordenar not in ORDENACAO_LOJAS:
        return {"error": "ordenar deve ser: nome, nota ou populares"}, 400

    somente_abertas = request.args.get("abertas", "").lower() in ("1", "true")

    nota_media = func.avg(AvaliacaoLoja.nota)
    total_vendido = func.coalesce(func.max(LojaPopularidade.total_vendido), 0)

    query = (
        db.session.query(
            Loja,
            Usuario,
            nota_media.label("nota_media"),
            func.count(AvaliacaoLoja.nota).label("total_avaliacoes"),
        )
        .join(Usuario, Usuario.cod_usuario == Loja.cod_usuario)
        .outerjoin(Pedido, Pedido.cod_loja == Loja.cod_loja)
        .outerjoin(AvaliacaoLoja, AvaliacaoLoja.cod_pedido == Pedido.cod_pedido)
        .outerjoin(LojaPopularidade, LojaPopularidade.cod_loja == Loja.cod_loja)
        .group_by(Loja.cod_loja, Usuario.cod_usuario)
    )

    if q:
        vende_o_item = exists().where(
            Produto.cod_loja == Loja.cod_loja,
            Produto.disponibilidade.is_(True),
            Produto.nome.contains(q, autoescape=True),
        )
        query = query.filter(
            or_(Usuario.nome.contains(q, autoescape=True), vende_o_item)
        )

    if categorias:
        query = query.filter(
            exists().where(
                Produto.cod_loja == Loja.cod_loja,
                Produto.disponibilidade.is_(True),
                Produto.cod_categoria.in_(categorias),
            )
        )

    if somente_abertas:
        query = query.filter(_aberta_agora_sql())

    if ordenar == "nota":
        query = query.order_by(nota_media.desc(), Usuario.nome)
    elif ordenar == "populares":
        query = query.order_by(total_vendido.desc(), Usuario.nome)
    else:
        query = query.order_by(Usuario.nome)

    total = query.count()
    linhas = query.limit(limite).offset(offset).all()

    return {
        "total": total,
        "lojas": [
            {
                "cod_loja": loja.cod_loja,
                "nome": usuario.nome,
                "foto_url": usuario.foto_url,
                "nota_media": round(float(nota), 1) if nota is not None else None,
                "total_avaliacoes": n_avaliacoes,
                "aberta": _loja_aberta(loja),
                "horario_abertura": loja.horario_abertura.strftime("%H:%M") if loja.horario_abertura else None,
                "horario_fecha": loja.horario_fecha.strftime("%H:%M") if loja.horario_fecha else None,
            }
            for loja, usuario, nota, n_avaliacoes in linhas
        ],
    }


@catalogo_bp.route("/pesquisa/itens", methods=["GET"])
def pesquisar_itens():
    q, categorias, limite, offset = _ler_busca()

    ordenar = request.args.get("ordenar", "nome")
    if ordenar not in ORDENACAO_ITENS:
        return {"error": "ordenar deve ser: nome, preco_asc, preco_desc ou populares"}, 400

    query = (
        db.session.query(Produto, Usuario.nome)
        .join(Loja, Loja.cod_loja == Produto.cod_loja)
        .join(Usuario, Usuario.cod_usuario == Loja.cod_usuario)
        .outerjoin(ProdutoPopularidade, ProdutoPopularidade.cod_produto == Produto.cod_produto)
        .filter(Produto.disponibilidade.is_(True))
    )

    if q:
        query = query.filter(
            or_(
                Produto.nome.contains(q, autoescape=True),
                Produto.descricao.contains(q, autoescape=True),
            )
        )

    if categorias:
        query = query.filter(Produto.cod_categoria.in_(categorias))

    if ordenar == "preco_asc":
        query = query.order_by(Produto.preco.asc(), Produto.nome)
    elif ordenar == "preco_desc":
        query = query.order_by(Produto.preco.desc(), Produto.nome)
    elif ordenar == "populares":
        query = query.order_by(ProdutoPopularidade.total_vendido.desc(), Produto.nome)
    else:
        query = query.order_by(Produto.nome)

    total = query.count()
    linhas = query.limit(limite).offset(offset).all()

    return {
        "total": total,
        "itens": [
            {
                "cod_produto": p.cod_produto,
                "nome": p.nome,
                "descricao": p.descricao,
                "preco": float(p.preco),
                "foto_url": p.foto_url,
                "cod_categoria": p.cod_categoria,
                "cod_loja": p.cod_loja,
                "loja": nome_loja,
            }
            for p, nome_loja in linhas
        ],
    }
