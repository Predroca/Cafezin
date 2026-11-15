(() => {
    const listaLojas = document.getElementById('listaLojasRecomendadas');
    const listaProdutos = document.getElementById('listaProdutosRecomendados');
    const listaGrupos = document.getElementById('listaLojasProdutos');

    function criarLinha(classe, largura) {
        const linha = document.createElement('span');
        linha.className = `placeholderLinha ${classe || ''}`.trim();
        linha.style.setProperty('--largura-linha', largura);
        linha.setAttribute('aria-hidden', 'true');
        return linha;
    }

    function criarLoja() {
        const loja = document.createElement('article');
        loja.className = 'lojaCard placeholderLoja';
        loja.setAttribute('aria-label', 'Espaço reservado para uma loja');

        const logo = document.createElement('span');
        logo.className = 'logoLoja placeholderMarca';
        logo.setAttribute('aria-hidden', 'true');

        const informacoes = document.createElement('div');
        informacoes.className = 'lojaInfo';
        informacoes.setAttribute('aria-hidden', 'true');
        informacoes.append(
            criarLinha('placeholderTitulo', '72%'),
            criarLinha('', '48%'),
            criarLinha('placeholderDetalhe', '86%'),
            criarLinha('placeholderEtiqueta', '36%')
        );
        loja.append(logo, informacoes);
        return loja;
    }

    function criarProduto() {
        const produto = document.createElement('article');
        produto.className = 'produtoCard placeholderProduto';
        produto.setAttribute('aria-label', 'Espaço reservado para um produto');

        const foto = document.createElement('div');
        foto.className = 'fotoProduto placeholderFoto';
        foto.setAttribute('aria-hidden', 'true');

        const informacoes = document.createElement('div');
        informacoes.className = 'produtoInfo';
        informacoes.setAttribute('aria-hidden', 'true');
        informacoes.append(
            criarLinha('placeholderDetalhe', '42%'),
            criarLinha('placeholderTitulo', '76%'),
            criarLinha('', '92%'),
            criarLinha('placeholderPreco', '34%')
        );

        const acao = document.createElement('span');
        acao.className = 'adicionar placeholderAcao';
        acao.setAttribute('aria-hidden', 'true');
        produto.append(foto, informacoes, acao);
        return produto;
    }

    function configurarExpansao(lista, botao, limite, rotulo) {
        const itens = Array.from(lista.children);
        if (!botao || itens.length <= limite) return;

        const atualizar = (expandido) => {
            itens.forEach((item, indice) => item.classList.toggle('catalogoOculto', !expandido && indice >= limite));
            botao.textContent = expandido ? `Ver menos ${rotulo}` : `Ver mais ${rotulo}`;
            botao.setAttribute('aria-expanded', String(expandido));
        };

        atualizar(false);
        botao.hidden = false;
        botao.addEventListener('click', () => atualizar(botao.getAttribute('aria-expanded') !== 'true'));
    }

    for (let indice = 0; indice < 4; indice += 1) {
        listaLojas.appendChild(criarLoja());
    }

    for (let indice = 0; indice < 8; indice += 1) {
        listaProdutos.appendChild(criarProduto());
    }

    for (let loja = 0; loja < 4; loja += 1) {
        const grupo = document.createElement('section');
        grupo.className = 'lojaComProdutos';
        grupo.setAttribute('aria-label', 'Espaço reservado para uma loja e seus produtos');
        grupo.appendChild(criarLoja());

        const produtos = document.createElement('div');
        produtos.className = 'listaProdutos catalogoVertical';
        for (let indice = 0; indice < 2; indice += 1) {
            produtos.appendChild(criarProduto());
        }
        grupo.appendChild(produtos);
        listaGrupos.appendChild(grupo);
    }

    configurarExpansao(listaLojas, document.getElementById('verMaisLojas'), 3, 'lojas');
    configurarExpansao(listaProdutos, document.getElementById('verMaisProdutos'), 4, 'produtos');
    configurarExpansao(listaGrupos, document.getElementById('verMaisGrupos'), 2, 'lojas');
})();
