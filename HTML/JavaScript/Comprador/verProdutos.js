/* ==========================================================
   verProdutos.js  (JavaScript/verProdutos.js)

   Página pública (sem login) para ver os produtos.
   - Qualquer clique em um produto leva para o login.
   - Sem sacola, sem favoritar, sem abrir loja.

   Rotas usadas (todas já existem no catalogo_bp.py e são públicas):
     GET /pesquisa/itens   -> produtos COM cod_loja
     GET /pesquisa/lojas   -> lojas: foto, nota, aberta/fechada
     GET /categorias       -> categorias (chips de filtro)
   O filtro por texto é feito aqui, no navegador (igual à pesquisa).
   ========================================================== */

(function () {
  "use strict";
    
  // Ajuste aqui se a API estiver em outro endereço.
  const API_URL = (window.API_URL || "http://localhost:5000").replace(/\/$/, "");
  const LOGIN_URL = "login.html";

  const estado = {
    termo: "",
    categoriasSelecionadas: new Set(), // cod_categoria
    ordenar: "relevancia",
    faixa: "todas",
    produtos: [],
    lojas: new Map(),   // cod_loja -> dados da loja
    categorias: [],     // [{cod_categoria, nome}]
  };

  const resultados = document.getElementById("resultadosProdutos");
  const campoBusca = document.getElementById("buscaProdutos");
  const chips = document.getElementById("chipsCategorias");
  const selectOrdenar = document.getElementById("ordenarProdutos");
  const selectPreco = document.getElementById("faixaPreco");
  const botaoLimpar = document.getElementById("limparFiltrosProdutos");

  /* ---------------- utilidades ---------------- */
  function normalizar(texto) {
    return String(texto || "")
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .toLowerCase()
      .trim();
  }

  function escapar(texto) {
    return String(texto ?? "").replace(/[&<>"']/g, (c) => ({
      "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
    }[c]));
  }

  function preco(valor) {
    return Number(valor || 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
  }

  function urlImagem(caminho) {
    if (!caminho) return null;
    if (/^(https?:)?\/\//i.test(caminho) || caminho.startsWith("data:")) return caminho;
    return API_URL + (caminho.startsWith("/") ? "" : "/") + caminho;
  }

  function iniciais(nome) {
    return String(nome || "?")
      .split(/\s+/).filter(Boolean).slice(0, 2)
      .map((p) => p[0].toUpperCase()).join("");
  }

  const porNome = (a, b) => String(a).localeCompare(String(b), "pt-BR");

  async function pegarJson(rota) {
    const resposta = await fetch(API_URL + rota);
    if (!resposta.ok) throw new Error("Erro " + resposta.status + " em " + rota);
    return resposta.json();
  }

  // o backend limita a 50 por chamada, então busca página por página
  async function pegarTudo(rota, campo) {
    const LIMITE = 50;
    let lista = [];
    for (let offset = 0; offset < 5000; offset += LIMITE) {
      const pagina = await pegarJson(rota + "?limite=" + LIMITE + "&offset=" + offset);
      const itens = pagina[campo] || [];
      lista = lista.concat(itens);
      if (!itens.length || lista.length >= (pagina.total || 0)) break;
    }
    return lista;
  }

  /* ---------------- carregamento ---------------- */
  async function carregarDados() {
    mostrarMensagem("Carregando produtos...", "bi-hourglass-split");

    const [produtos, lojas, dadosCategorias] = await Promise.all([
      pegarTudo("/pesquisa/itens", "itens"),
      pegarTudo("/pesquisa/lojas", "lojas").catch(() => []),
      pegarJson("/categorias").catch(() => ({ categorias: [] })),
    ]);

    estado.produtos = produtos;
    estado.categorias = dadosCategorias.categorias || [];
    lojas.forEach((l) => estado.lojas.set(l.cod_loja, l));
  }

  /* ---------------- HTML ---------------- */
  function logoLojaHtml(nome, foto) {
    const img = urlImagem(foto);
    return img ? '<img src="' + escapar(img) + '" alt="">' : escapar(iniciais(nome));
  }

  function notaHtml(loja) {
    if (!loja || !loja.total_avaliacoes || loja.nota_media === null || loja.nota_media === undefined) {
      return "<small>Sem avaliações</small>";
    }
    const n = loja.total_avaliacoes;
    return '<small><strong><i class="bi bi-star-fill"></i> ' +
      String(loja.nota_media).replace(".", ",") + "</strong> · " +
      n + (n === 1 ? " avaliação" : " avaliações") + "</small>";
  }

  function statusHtml(loja) {
    if (!loja || loja.aberta === null || loja.aberta === undefined) return "";
    const horario = loja.horario_abertura && loja.horario_fecha
      ? " · " + loja.horario_abertura + " às " + loja.horario_fecha : "";
    return "<b>" + (loja.aberta ? "Aberta agora" : "Fechada") + escapar(horario) + "</b>";
  }

  function cardProduto(p) {
    const img = urlImagem(p.foto_url);
    const foto = img
      ? '<div class="fotoProduto"><img class="imagemProdutoMaisPedido" src="' + escapar(img) + '" alt="' + escapar(p.nome) + '"></div>'
      : '<div class="placeholderFoto fotoProduto" role="img" aria-label="Sem foto de ' + escapar(p.nome) + '">' +
          '<i class="bi bi-image"></i><span>Foto do produto</span></div>';

    // link para o login: funciona com clique, teclado e "abrir em nova aba"
    return (
      '<a class="produtoCard" href="' + LOGIN_URL + '" aria-label="' + escapar(p.nome) + ', ' + escapar(preco(p.preco)) + '. Entrar para continuar">' +
        foto +
        '<div class="produtoInfo">' +
          '<h3 class="produtoNome">' + escapar(p.nome) + "</h3>" +
          '<strong class="preco">' + preco(p.preco) + "</strong>" +
        "</div>" +
      "</a>"
    );
  }

  function blocoLoja(codLoja, nomeLoja, produtos) {
    const loja = estado.lojas.get(codLoja);
    const nome = (loja && loja.nome) || nomeLoja;
    return (
      '<div class="lojaBloco">' +
        '<div class="lojaTopo">' +
          '<article class="lojaCard lojaCardItens lojaCardSemAcao">' +
            '<div class="logoLoja">' + logoLojaHtml(nome, loja && loja.foto_url) + "</div>" +
            '<div class="lojaInfo">' +
              "<h3>" + escapar(nome) + "</h3>" +
              notaHtml(loja) +
              statusHtml(loja) +
            "</div>" +
          "</article>" +
        "</div>" +
        '<div class="listaProdutos listaProdutosLoja">' + produtos.map(cardProduto).join("") + "</div>" +
      "</div>"
    );
  }

  function mostrarMensagem(texto, icone) {
    resultados.innerHTML =
      '<p class="mensagemVerProdutos"><i class="bi ' + (icone || "bi-search") + '" aria-hidden="true"></i> ' +
      escapar(texto) + "</p>";
  }

  /* ---------------- filtros ---------------- */
  // "bolo" acha "Fatia de bolo", mas "ol" não acha "Bolo" (igual à pesquisa)
  function nomeCombina(nome) {
    const termo = normalizar(estado.termo);
    if (!termo) return true;
    const n = normalizar(nome);
    return n.startsWith(termo) || n.split(/[\s\-\/(),]+/).some((p) => p.startsWith(termo));
  }

  function dentroDaFaixa(valor) {
    const v = Number(valor);
    switch (estado.faixa) {
      case "ate10": return v <= 10;
      case "10a20": return v > 10 && v <= 20;
      case "acima20": return v > 20;
      default: return true;
    }
  }

  function ordenarProdutos(lista) {
    const criterios = {
      menor: (a, b) => a.preco - b.preco || porNome(a.nome, b.nome),
      maior: (a, b) => b.preco - a.preco || porNome(a.nome, b.nome),
      nome: (a, b) => porNome(a.nome, b.nome),
    };
    const criterio = criterios[estado.ordenar];
    return criterio ? lista.slice().sort(criterio) : lista;
  }

  function filtrosAtivos() {
    return estado.categoriasSelecionadas.size > 0 || estado.ordenar !== "relevancia" || estado.faixa !== "todas";
  }

  function renderizar() {
    botaoLimpar.hidden = !filtrosAtivos();

    let produtos = estado.produtos.filter((p) => nomeCombina(p.nome) && dentroDaFaixa(p.preco));
    if (estado.categoriasSelecionadas.size) {
      produtos = produtos.filter((p) => estado.categoriasSelecionadas.has(p.cod_categoria));
    }

    if (!produtos.length) {
      mostrarMensagem(
        estado.termo || filtrosAtivos()
          ? "Nenhum produto encontrado com esses filtros."
          : "Nenhum produto disponível no momento."
      );
      return;
    }

    // agrupa por loja
    const grupos = new Map();
    produtos.forEach((p) => {
      if (!grupos.has(p.cod_loja)) grupos.set(p.cod_loja, { cod: p.cod_loja, nome: p.loja, produtos: [] });
      grupos.get(p.cod_loja).produtos.push(p);
    });

    const lista = Array.from(grupos.values()).sort((a, b) => porNome(a.nome, b.nome));
    const n = produtos.length;
    const l = lista.length;

    resultados.innerHTML =
      '<p class="contagemVerProdutos">' + n + (n === 1 ? " produto" : " produtos") +
      " em " + l + (l === 1 ? " loja" : " lojas") + "</p>" +
      lista.map((g) => blocoLoja(g.cod, g.nome, ordenarProdutos(g.produtos))).join("");
  }

  /* ---------------- controles ---------------- */
  function criarChips() {
    chips.innerHTML = "";
    estado.categorias.forEach((c) => {
      const botao = document.createElement("button");
      botao.type = "button";
      botao.className = "filtroVerProdutos";
      botao.setAttribute("aria-pressed", "false");
      botao.textContent = c.nome;
      botao.addEventListener("click", () => {
        const marcado = !estado.categoriasSelecionadas.has(c.cod_categoria);
        if (marcado) estado.categoriasSelecionadas.add(c.cod_categoria);
        else estado.categoriasSelecionadas.delete(c.cod_categoria);
        botao.classList.toggle("selecionado", marcado);
        botao.setAttribute("aria-pressed", String(marcado));
        renderizar();
      });
      chips.appendChild(botao);
    });
  }

  // ?categoria=Doces (vindo do carrossel da página inicial): marca o chip correspondente.
  // Compara pelo nome, sem acento e sem diferenciar maiúsculas; se não achar, abre sem filtro.
  function selecionarCategoriaDaUrl(nomeCategoria) {
    const alvo = normalizar(nomeCategoria);
    if (!alvo) return;

    let indice = estado.categorias.findIndex((c) => normalizar(c.nome) === alvo);
    if (indice === -1) {
      indice = estado.categorias.findIndex((c) => {
        const nome = normalizar(c.nome);
        return nome.startsWith(alvo) || alvo.startsWith(nome);
      });
    }
    if (indice === -1) return;

    estado.categoriasSelecionadas.add(estado.categorias[indice].cod_categoria);

    const botao = chips.children[indice];
    if (botao) {
      botao.classList.add("selecionado");
      botao.setAttribute("aria-pressed", "true");
    }
  }

  function configurarControles() {
    let espera;
    campoBusca.addEventListener("input", () => {
      clearTimeout(espera);
      espera = setTimeout(() => {
        estado.termo = campoBusca.value.trim();
        renderizar();
      }, 200);
    });

    selectOrdenar.addEventListener("change", () => {
      estado.ordenar = selectOrdenar.value;
      renderizar();
    });

    selectPreco.addEventListener("change", () => {
      estado.faixa = selectPreco.value;
      renderizar();
    });

    botaoLimpar.addEventListener("click", () => {
      estado.categoriasSelecionadas.clear();
      estado.ordenar = "relevancia";
      estado.faixa = "todas";
      selectOrdenar.value = "relevancia";
      selectPreco.value = "todas";
      chips.querySelectorAll(".filtroVerProdutos").forEach((b) => {
        b.classList.remove("selecionado");
        b.setAttribute("aria-pressed", "false");
      });
      renderizar();
    });
  }

  /* ---------------- início ---------------- */
  async function iniciar() {
    const q = new URLSearchParams(window.location.search).get("q");
    if (q) {
      estado.termo = q.trim();
      campoBusca.value = estado.termo;
    }

    configurarControles();

    try {
      await carregarDados();
    } catch (erro) {
      console.error(erro);
      mostrarMensagem("Não foi possível conectar ao servidor.", "bi-exclamation-circle");
      return;
    }

    criarChips();
    selecionarCategoriaDaUrl(new URLSearchParams(window.location.search).get("categoria"));
    renderizar();
  }

  document.addEventListener("DOMContentLoaded", iniciar);
})();