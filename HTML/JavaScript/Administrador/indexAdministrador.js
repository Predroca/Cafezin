/* ==========================================================
   indexAdministrador.js  (JavaScript/Administrador/indexAdministrador.js)

   Dá vida ao dashboard do administrador com dados do backend
   (admin_bp.py). O token fica no localStorage com a chave "token".

   Rotas usadas:
     GET /admin/dashboard                  pedidos_hoje, faturado_hoje,
                                           compradores_cadastrados, lojas_cadastradas
     GET /admin/usuarios/<id>              nome e foto do administrador logado
     GET /admin/pedidos                    pedidos recentes, base do gráfico e
                                           contagem por status (pedidos em andamento)

   O gráfico de vendas soma, no navegador, os pedidos (exceto cancelados)
   por dia (7 e 30 dias) ou por mês (este ano), paginando /admin/pedidos
   (100 por vez) até passar do início do período.
   ========================================================== */
(function () {
  "use strict";

  const API_URL = (window.API_URL || "http://localhost:5000").replace(/\/$/, "");
  const TOKEN_KEY = "token";
  const LOGIN_URL = "login.html";
  const HOME_URL = "index.html"; // página inicial comum (deslogado)
  const ATUALIZAR_A_CADA_MS = 60 * 1000;

  const PEDIDOS_POR_PAGINA = 100;   // máximo aceito pelo backend
  const MAX_PAGINAS_GRAFICO = 50;   // até 5.000 pedidos por gráfico
  const PEDIDOS_RECENTES = 4;

  const STATUS_EM_ANDAMENTO = ["Pendente", "Em preparo", "Em andamento"];

  const NOMES_MESES = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];
  const DESCRICAO_VENDAS = "Acompanhe o desempenho da plataforma.";

  const $ = (id) => document.getElementById(id);

  let saindo = false;
  let grafico = null;
  let sequenciaGrafico = 0;

  /* ---------------- utilidades ---------------- */
  const moeda = (v) =>
    Number(v || 0).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });

  const inteiro = (v) => Number(v || 0).toLocaleString("pt-BR");

  const dois = (n) => String(n).padStart(2, "0");
  const chaveDia = (d) => d.getFullYear() + "-" + dois(d.getMonth() + 1) + "-" + dois(d.getDate());

  function escapar(texto) {
    return String(texto ?? "").replace(/[&<>"']/g, (c) => ({
      "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
    }[c]));
  }

  function definir(id, texto) {
    const el = $(id);
    if (el) el.textContent = texto;
  }

  function lerToken() {
    try { return localStorage.getItem(TOKEN_KEY); } catch { return null; }
  }

  function sairParaLogin() {
    if (saindo) return;
    saindo = true;
    try { localStorage.removeItem(TOKEN_KEY); } catch { /* segue para o login */ }
    window.location.replace(LOGIN_URL);
  }

  /* ---------------- sair da conta ---------------- */
  function sairDaConta() {
    saindo = true; // evita que uma resposta atrasada mande para o login
    try {
      localStorage.removeItem(TOKEN_KEY);
      localStorage.removeItem("cafezinSessao");
    } catch { /* a navegação ainda deve ocorrer sem acesso ao armazenamento */ }
    try { sessionStorage.clear(); } catch { /* idem */ }
    window.location.replace(HOME_URL);
  }

  function configurarSaida() {
    const modal = $("modalSair");
    const abrir = $("abrirSair");
    if (!modal || !abrir) return;

    const cancelar = $("cancelarSair");

    abrir.addEventListener("click", () => {
      if (typeof modal.showModal === "function") {
        modal.showModal();
        cancelar.focus();
      } else if (window.confirm("Sair da sua conta?")) {
        sairDaConta();
      }
    });

    cancelar.addEventListener("click", () => modal.close());
    modal.addEventListener("click", (evento) => {
      if (evento.target === modal) modal.close(); // clique fora do cartão
    });
    $("confirmarSair").addEventListener("click", sairDaConta);
  }

  function mostrarAviso(mensagem) {
    const aviso = $("avisoDashboard");
    if (!aviso) return;
    aviso.textContent = mensagem || "";
    aviso.hidden = !mensagem;
  }

  function urlFoto(caminho) {
    if (!caminho) return null;
    if (/^(https?:)?\/\//i.test(caminho) || caminho.startsWith("data:")) return caminho;
    return API_URL + (caminho.startsWith("/") ? "" : "/") + caminho;
  }

  // foto do administrador no círculo do cabeçalho; sem foto, fica o ícone
  function mostrarFotoNoCabecalho(fotoUrl) {
    const url = urlFoto(fotoUrl);
    const link = document.querySelector("a.perfilAdministrador");
    if (!url || !link) return;

    const img = document.createElement("img");
    img.className = "perfilFoto";
    img.alt = "";
    img.src = url;
    img.addEventListener("error", () => {
      const icone = document.createElement("i");
      icone.className = "bi bi-person-circle";
      icone.setAttribute("aria-hidden", "true");
      link.replaceChildren(icone);
      link.classList.remove("perfilComFoto");
    });

    link.replaceChildren(img);
    link.classList.add("perfilComFoto");
  }

  // o JWT carrega o código do usuário em "sub"
  function codigoDoUsuario(token) {
    try {
      const corpo = token.split(".")[1].replace(/-/g, "+").replace(/_/g, "/");
      const sub = JSON.parse(atob(corpo)).sub;
      return sub === undefined || sub === null ? null : String(sub);
    } catch {
      return null;
    }
  }

  /* ---------------- API ---------------- */
  async function pegar(rota) {
    const token = lerToken();
    if (!token) {
      sairParaLogin();
      throw Object.assign(new Error("Sessão não encontrada."), { sessao: true });
    }

    let resposta;
    try {
      resposta = await fetch(API_URL + rota, {
        headers: { Accept: "application/json", Authorization: "Bearer " + token },
      });
    } catch {
      throw new Error("Não foi possível conectar ao servidor.");
    }

    let dados = null;
    try { dados = await resposta.json(); } catch { /* resposta sem JSON */ }

    if (resposta.status === 401 || resposta.status === 422) {
      sairParaLogin();
      throw Object.assign(new Error("Sessão expirada."), { sessao: true });
    }
    if (resposta.status === 403) {
      throw new Error("Acesso restrito a administradores.");
    }
    if (!resposta.ok) {
      throw new Error((dados && (dados.error || dados.msg)) || "Erro inesperado (" + resposta.status + ").");
    }
    return dados;
  }

  /* ---------------- cards e usuários ---------------- */
  // "total" de uma listagem paginada; null se a consulta falhar (sessão expirada continua propagando)
  function contagem(rota) {
    return pegar(rota)
      .then((dados) => (Number.isFinite(Number(dados.total)) ? Number(dados.total) : null))
      .catch((erro) => {
        if (erro.sessao) throw erro;
        return null;
      });
  }

  async function carregarResumo() {
    const [dash, ...porStatus] = await Promise.all([
      pegar("/admin/dashboard"),
      ...STATUS_EM_ANDAMENTO.map((status) =>
        contagem("/admin/pedidos?limite=1&status=" + encodeURIComponent(status))
      ),
    ]);

    const pedidos = Number(dash.pedidos_hoje || 0);
    const faturado = Number(dash.faturado_hoje || 0);
    const compradores = Number(dash.compradores_cadastrados || 0);
    const lojas = Number(dash.lojas_cadastradas || 0);
    const emAndamento = porStatus.some((n) => n === null) ? null : porStatus.reduce((a, b) => a + b, 0);

    definir("resumoVendas", moeda(faturado));
    definir("resumoVendasInfo", pedidos > 0 ? "Ticket médio " + moeda(faturado / pedidos) : "Nenhum pedido hoje ainda");

    definir("resumoPedidos", inteiro(pedidos));
    definir("resumoEmAndamento", emAndamento === null ? "—" : inteiro(emAndamento));

    definir("resumoUsuarios", inteiro(compradores + lojas));

    definir("usuariosLojas", inteiro(lojas));
    definir("usuariosCompradores", inteiro(compradores));

    const agora = new Date();
    definir(
      "dataAtualizacao",
      "Atualizado em " + agora.toLocaleDateString("pt-BR") + " às " +
        agora.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" })
    );
  }

  async function carregarNome() {
    const codigo = codigoDoUsuario(lerToken() || "");
    if (!codigo) return;

    try {
      const usuario = await pegar("/admin/usuarios/" + encodeURIComponent(codigo));
      const primeiroNome = String(usuario.nome || "").trim().split(/\s+/)[0];
      if (primeiroNome) definir("nomeAdministrador", " " + primeiroNome + "! ");
      mostrarFotoNoCabecalho(usuario.foto_url);
    } catch { /* fica o "administrador!" padrão e o ícone */ }
  }

  /* ---------------- menu: destaca a seção que está na tela ---------------- */
  function destacarMenuPorRolagem() {
    if (!("IntersectionObserver" in window)) return;

    const links = Array.from(document.querySelectorAll('.navLinks a[href^="#"]'));
    const secoes = links
      .map((link) => document.getElementById(link.getAttribute("href").slice(1)))
      .filter(Boolean);

    const observador = new IntersectionObserver((entradas) => {
      entradas.forEach((entrada) => {
        if (!entrada.isIntersecting) return;
        links.forEach((link) =>
          link.classList.toggle("ativo", link.getAttribute("href") === "#" + entrada.target.id)
        );
      });
    }, { rootMargin: "-40% 0px -55% 0px" });

    secoes.forEach((secao) => observador.observe(secao));
  }

  /* ---------------- gráfico de vendas ---------------- */
  function montarPeriodo(tipo) {
    const hoje = new Date();

    if (tipo === "ano") {
      const ano = hoje.getFullYear();
      const chaves = [];
      const labels = [];
      for (let m = 0; m <= hoje.getMonth(); m++) {
        chaves.push(ano + "-" + dois(m + 1));
        labels.push(NOMES_MESES[m]);
      }
      return { chaves, labels, tamanho: 7, inicio: ano + "-01-01" };
    }

    const dias = tipo === "30d" ? 30 : 7;
    const chaves = [];
    const labels = [];
    for (let i = dias - 1; i >= 0; i--) {
      const d = new Date(hoje.getFullYear(), hoje.getMonth(), hoje.getDate() - i);
      chaves.push(chaveDia(d));
      labels.push(dois(d.getDate()) + "/" + dois(d.getMonth() + 1));
    }
    return { chaves, labels, tamanho: 10, inicio: chaves[0] };
  }

  // /admin/pedidos vem do mais novo para o mais antigo: para quando passar do início
  async function pedidosDesde(inicio) {
    let lista = [];

    for (let pagina = 0; pagina < MAX_PAGINAS_GRAFICO; pagina++) {
      const offset = pagina * PEDIDOS_POR_PAGINA;
      const dados = await pegar("/admin/pedidos?limite=" + PEDIDOS_POR_PAGINA + "&offset=" + offset);
      const itens = dados.pedidos || [];
      lista = lista.concat(itens);

      const ultimo = itens[itens.length - 1];
      const acabou = !itens.length || offset + PEDIDOS_POR_PAGINA >= Number(dados.total || 0);
      const passouDoInicio = ultimo && String(ultimo.data_pedido).slice(0, 10) < inicio;

      if (acabou || passouDoInicio) return { lista, truncado: false };
    }
    return { lista, truncado: true };
  }

  function graficoIndisponivel(mensagem) {
    $("graficoVendas").hidden = true;
    const vazio = $("graficoVazio");
    vazio.textContent = mensagem;
    vazio.hidden = false;
  }

  function desenharGrafico(labels, valores) {
    $("graficoVazio").hidden = true;
    $("graficoVendas").hidden = false;

    if (grafico) {
      grafico.data.labels = labels;
      grafico.data.datasets[0].data = valores;
      grafico.update();
      return;
    }

    const cor = getComputedStyle(document.documentElement).getPropertyValue("--cor-laranja").trim() || "#c8742f";
    grafico = new window.Chart($("graficoVendas"), {
      type: "line",
      data: {
        labels,
        datasets: [{
          label: "Vendas",
          data: valores,
          borderColor: cor,
          backgroundColor: cor + "2e",
          fill: true,
          tension: 0.35,
        }],
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
          legend: { display: false },
          tooltip: { callbacks: { label: (item) => moeda(item.parsed.y) } },
        },
        scales: { y: { beginAtZero: true, ticks: { callback: (v) => moeda(v) } } },
      },
    });
  }

  async function carregarVendas() {
    if (!window.Chart) {
      graficoIndisponivel("Não foi possível carregar o gráfico.");
      return;
    }

    const minha = ++sequenciaGrafico; // ignora respostas de uma escolha anterior do período
    const periodo = montarPeriodo($("seletorPeriodo").value);
    const { lista, truncado } = await pedidosDesde(periodo.inicio);
    if (minha !== sequenciaGrafico) return;

    const somas = new Map(periodo.chaves.map((c) => [c, 0]));
    lista.forEach((p) => {
      if (p.status === "Cancelado") return; // mesma regra do faturado_hoje
      const chave = String(p.data_pedido).slice(0, periodo.tamanho);
      if (somas.has(chave)) somas.set(chave, somas.get(chave) + Number(p.valor_total || 0));
    });

    const valores = periodo.chaves.map((c) => Math.round(somas.get(c) * 100) / 100);
    desenharGrafico(periodo.labels, valores);

    definir("descricaoVendas", truncado
      ? "Considera os " + inteiro(MAX_PAGINAS_GRAFICO * PEDIDOS_POR_PAGINA) + " pedidos mais recentes."
      : DESCRICAO_VENDAS);
  }

  /* ---------------- pedidos recentes ---------------- */
  const CLASSE_STATUS = {
    "Entregue": "entregue",
    "Em andamento": "andamento",
    "Em preparo": "preparando",
    "Pendente": "preparando",
    "Cancelado": "cancelado",
  };

  function linhaPedido(p) {
    const classe = CLASSE_STATUS[p.status] || "preparando";
    return (
      "<tr>" +
        "<td>#" + String(p.cod_pedido ?? "").padStart(5, "0") + "</td>" +
        "<td>" + escapar(p.comprador) + "</td>" +
        "<td>" + escapar(p.loja) + "</td>" +
        "<td>" + moeda(p.valor_total) + "</td>" +
        '<td><span class="status ' + classe + '">' + escapar(p.status) + "</span></td>" +
      "</tr>"
    );
  }

  async function carregarPedidos() {
    const dados = await pegar("/admin/pedidos?limite=" + PEDIDOS_RECENTES);
    const lista = dados.pedidos || [];

    $("tabelaPedidos").innerHTML = lista.length
      ? lista.map(linhaPedido).join("")
      : '<tr><td colspan="5" class="celulaVazia">Nenhum pedido realizado ainda.</td></tr>';
  }

  /* ---------------- atualização ---------------- */
  async function atualizar(incluirGraficoAno = true) {
    const tarefas = [carregarResumo(), carregarPedidos()];
    if (incluirGraficoAno || $("seletorPeriodo").value !== "ano") {
      tarefas.push(carregarVendas().catch((erro) => {
        if (!erro.sessao) graficoIndisponivel("Não foi possível carregar o gráfico.");
        throw erro;
      }));
    }

    const resultados = await Promise.allSettled(tarefas);
    const falha = resultados.find((r) => r.status === "rejected" && !(r.reason && r.reason.sessao));
    mostrarAviso(falha ? falha.reason.message : "");
  }

  function iniciar() {
    if (!lerToken()) {
      sairParaLogin();
      return;
    }

    $("seletorPeriodo").addEventListener("change", () => {
      carregarVendas().catch((erro) => {
        if (erro.sessao) return;
        graficoIndisponivel("Não foi possível carregar o gráfico.");
        mostrarAviso(erro.message);
      });
    });

    configurarSaida();
    destacarMenuPorRolagem();
    carregarNome();
    atualizar();

    // mantém os números vivos enquanto a aba está aberta
    // (o gráfico "este ano" é o mais pesado: só recarrega quando o período é trocado)
    setInterval(() => {
      if (document.visibilityState === "visible") atualizar(false);
    }, ATUALIZAR_A_CADA_MS);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", iniciar);
  } else {
    iniciar();
  }
})();
