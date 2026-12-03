/* ==========================================================
   avatarHeader.js  (JavaScript/Comprador/avatarHeader.js)

   Troca o ícone de perfil (círculo) do cabeçalho pela foto do
   comprador. Basta incluir este script nas páginas que têm
   <a class="perfil"> no cabeçalho.

   - Mostra a última foto conhecida na hora (cache no localStorage)
     e confirma com GET /comprador/perfil em seguida.
   - Sem token / sem foto / erro: mantém o ícone padrão.
   - A página de perfil chama CafezinAvatar.atualizar(foto_url)
     depois de enviar uma foto nova.
   ========================================================== */
(function () {
  "use strict";

  const API_URL = (window.API_URL || "http://localhost:5000").replace(/\/$/, "");
  const TOKEN_KEY = "token";
  const CACHE_KEY = "cafezinFotoPerfil";

  // "/uploads/usuarios/abc.jpg" -> "http://localhost:5000/uploads/usuarios/abc.jpg"
  function urlFoto(caminho) {
    if (!caminho) return null;
    if (/^(https?:)?\/\//i.test(caminho) || caminho.startsWith("data:") || caminho.startsWith("blob:")) {
      return caminho;
    }
    return API_URL + (caminho.startsWith("/") ? "" : "/") + caminho;
  }

  function lerCache() {
    try { return localStorage.getItem(CACHE_KEY); } catch { return null; }
  }

  function guardarCache(fotoUrl) {
    try {
      if (fotoUrl) localStorage.setItem(CACHE_KEY, fotoUrl);
      else localStorage.removeItem(CACHE_KEY);
    } catch { /* sem espaço: só não guarda */ }
  }

  function iconePadrao(link) {
    const icone = document.createElement("i");
    icone.className = "bi bi-person-circle";
    icone.setAttribute("aria-hidden", "true");
    link.replaceChildren(icone);
    link.classList.remove("perfilComFoto");
  }

  function aplicar(fotoUrl) {
    const url = urlFoto(fotoUrl);

    document.querySelectorAll("a.perfil").forEach((link) => {
      if (!url) {
        iconePadrao(link);
        return;
      }

      const img = document.createElement("img");
      img.className = "perfilFoto";
      img.alt = "";
      img.src = url;
      img.addEventListener("error", () => iconePadrao(link)); // arquivo sumiu: volta ao ícone

      link.replaceChildren(img);
      link.classList.add("perfilComFoto");
    });
  }

  // chamada pela página de perfil após trocar a foto
  function atualizar(fotoUrl) {
    guardarCache(fotoUrl);
    aplicar(fotoUrl);
  }

  async function iniciar() {
    const token = localStorage.getItem(TOKEN_KEY);

    if (!token) {
      guardarCache(null);
      return;
    }

    // 1) foto conhecida aparece sem esperar a rede
    const emCache = lerCache();
    if (emCache) aplicar(emCache);

    // 2) confirma com o backend (a foto pode ter sido trocada em outro lugar)
    try {
      const resposta = await fetch(API_URL + "/comprador/perfil", {
        headers: { Accept: "application/json", Authorization: "Bearer " + token },
      });
      if (!resposta.ok) return; // não é comprador ou sessão expirada: deixa como está

      const perfil = await resposta.json();
      const fotoUrl = perfil.foto_url || null;

      if (fotoUrl !== emCache) atualizar(fotoUrl);
    } catch {
      /* offline: segue com o que já está na tela */
    }
  }

  window.CafezinAvatar = { atualizar, urlFoto };

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", iniciar);
  } else {
    iniciar();
  }
})();