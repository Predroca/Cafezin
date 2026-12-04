document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('.carouselCategorias').forEach((wrapper) => {
        const lista = wrapper.querySelector('.listaCategorias');
        const esquerda = wrapper.querySelector('.setaCategoriasEsquerda');
        const direita = wrapper.querySelector('.setaCategoriasDireita');

        if (!lista || !esquerda || !direita) return;

        const atualizarControles = () => {
            const margem = 2;
            const maxScroll = Math.max(0, lista.scrollWidth - lista.clientWidth);
            const podeVoltar = lista.scrollLeft > margem;
            const podeAvancar = lista.scrollLeft < maxScroll - margem;

            wrapper.classList.toggle('temCategoriasEsquerda', podeVoltar);
            wrapper.classList.toggle('temCategoriasDireita', podeAvancar);
            esquerda.hidden = !podeVoltar;
            direita.hidden = !podeAvancar;
        };

        const rolar = (direcao) => {
            const passo = Math.max(lista.clientWidth * 0.75, 180);
            const comportamento = window.matchMedia('(prefers-reduced-motion: reduce)').matches
                ? 'auto'
                : 'smooth';

            lista.scrollBy({ left: direcao * passo, behavior: comportamento });
        };

        esquerda.addEventListener('click', () => rolar(-1));
        direita.addEventListener('click', () => rolar(1));
        lista.addEventListener('scroll', atualizarControles, { passive: true });
        window.addEventListener('resize', atualizarControles);
        window.addEventListener('load', atualizarControles);

        atualizarControles();
        if ('ResizeObserver' in window) {
            new ResizeObserver(atualizarControles).observe(lista);
        }
    });

    document.querySelectorAll('.listaLojasWraper').forEach((wrapper) => {
        const lista = wrapper.querySelector('.listaLojasOut');
        const esquerda = wrapper.querySelector('.setaLojasEsquerda');
        const direita = wrapper.querySelector('.setaLojasDireita');

        if (!lista || !esquerda || !direita) {
            console.error('Lista ou botões das cafeterias não encontrados:', wrapper);
            return;
        }

        // Liga/desliga os degradês conforme a posição do scroll
        const atualizarDegrades = () => {
            const margem = 2; // tolerância para arredondamentos de pixel
            const maxScroll = lista.scrollWidth - lista.clientWidth;

            wrapper.classList.toggle('temEsquerda', lista.scrollLeft > margem);
            wrapper.classList.toggle('temDireita', lista.scrollLeft < maxScroll - margem);
        };

        direita.addEventListener('click', () => {
            lista.scrollBy({
                left: 300,
                behavior: 'smooth'
            });
        });

        esquerda.addEventListener('click', () => {
            lista.scrollBy({
                left: -300,
                behavior: 'smooth'
            });
        });

        // Atualiza durante o scroll (setas, trackpad ou dedo) e ao redimensionar
        lista.addEventListener('scroll', atualizarDegrades, { passive: true });
        window.addEventListener('resize', atualizarDegrades);

        // Estado inicial (e depois que as imagens carregarem e mudarem a largura)
        atualizarDegrades();
        window.addEventListener('load', atualizarDegrades);

        // Os cards chegam depois, via fetch (secoesInicio.js): recalcula quando a lista mudar
        new MutationObserver(atualizarDegrades).observe(lista, { childList: true });
        if ('ResizeObserver' in window) {
            new ResizeObserver(atualizarDegrades).observe(lista);
        }
    });
});
