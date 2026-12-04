/* ==========================================================
   avatarHeader.js  (JavaScript/Comprador/avatarHeader.js)

   Troca o ícone de perfil do cabeçalho pela foto do usuário
   logado. Funciona nos dois painéis:

     - comprador: <a class="perfil">      (GET /comprador/perfil)
     - loja:      <a class="perfilLoja">  (GET /loja/perfil)

   Basta incluir este script nas páginas que têm um desses links.

   - Mostra a última foto conhecida na hora (cache no localStorage)
     e confirma com o backend em seguida.
   - Sem token / sem foto / erro: mantém o ícone padrão.
   - As páginas de perfil chamam CafezinAvatar.atualizar(foto_url)
     depois de enviar uma foto nova e CafezinAvatar.limpar() ao sair.
   ========================================================== */
(function () {
  "use strict";

  const API_URL = (window.API_URL || "http://localhost:5000").replace(/\/$/, "");
  const TOKEN_KEY = "token";

  const PERFIS = [
    { seletor: "a.perfil",     rota: "/comprador/perfil", cache: "cafezinFotoPerfil", icone: "bi-person-circle" },
    { seletor: "a.perfilLoja", rota: "/loja/perfil",      cache: "cafezinFotoLoja",   icone: "bi-shop" },
  ];

  // só os perfis cujo link existe nesta página
  function ativos() {
    return PERFIS.filter((p) => document.querySelector(p.seletor));
  }

  // "/uploads/usuarios/abc.jpg" -> "http://localhost:5000/uploads/usuarios/abc.jpg"
  function urlFoto(caminho) {
    if (!caminho) return null;
    if (/^(https?:)?\/\//i.test(caminho) || caminho.startsWith("data:") || caminho.startsWith("blob:")) {
      return caminho;
    }
    return API_URL + (caminho.startsWith("/") ? "" : "/") + caminho;
  }

  function lerCache(chave) {
    try { return localStorage.getItem(chave); } catch { return null; }
  }

  function guardarCache(chave, fotoUrl) {
    try {
      if (fotoUrl) localStorage.setItem(chave, fotoUrl);
      else localStorage.removeItem(chave);
    } catch { /* sem espaço: só não guarda */ }
  }

  function iconePadrao(link, perfil) {
    const icone = document.createElement("i");
    icone.className = "bi " + perfil.icone;
    icone.setAttribute("aria-hidden", "true");
    link.replaceChildren(icone);
    link.classList.remove("perfilComFoto");
  }

  function aplicar(perfil, fotoUrl) {
    const url = urlFoto(fotoUrl);

    document.querySelectorAll(perfil.seletor).forEach((link) => {
      if (!url) {
        iconePadrao(link, perfil);
        return;
      }

      const img = document.createElement("img");
      img.className = "perfilFoto";
      img.alt = "";
      img.src = url;
      img.addEventListener("error", () => iconePadrao(link, perfil)); // arquivo sumiu: volta ao ícone

      link.replaceChildren(img);
      link.classList.add("perfilComFoto");
    });
  }

  // chamada pela página de perfil após trocar a foto
  function atualizar(fotoUrl) {
    ativos().forEach((perfil) => {
      guardarCache(perfil.cache, fotoUrl);
      aplicar(perfil, fotoUrl);
    });
  }

  // chamada ao sair da conta: não deixa a foto de um usuário para o próximo
  function limpar() {
    PERFIS.forEach((perfil) => guardarCache(perfil.cache, null));
  }

  async function iniciarPerfil(perfil, token) {
    // 1) foto conhecida aparece sem esperar a rede
    const emCache = lerCache(perfil.cache);
    if (emCache) aplicar(perfil, emCache);

    // 2) confirma com o backend (a foto pode ter sido trocada em outro lugar)
    try {
      const resposta = await fetch(API_URL + perfil.rota, {
        headers: { Accept: "application/json", Authorization: "Bearer " + token },
      });
      if (!resposta.ok) return; // outro tipo de conta ou sessão expirada: deixa como está

      const dados = await resposta.json();
      const fotoUrl = dados.foto_url || null;

      if (fotoUrl !== emCache) {
        guardarCache(perfil.cache, fotoUrl);
        aplicar(perfil, fotoUrl);
      }
    } catch {
      /* offline: segue com o que já está na tela */
    }
  }

  function iniciar() {
    const token = localStorage.getItem(TOKEN_KEY);
    const lista = ativos();

    if (!token) {
      lista.forEach((perfil) => guardarCache(perfil.cache, null));
      return;
    }

    lista.forEach((perfil) => iniciarPerfil(perfil, token));
  }

  window.CafezinAvatar = { atualizar, limpar, urlFoto };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", iniciar);
  } else {
    iniciar();
  }
})();