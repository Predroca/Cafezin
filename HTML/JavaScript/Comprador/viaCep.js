/*
 * Cafézin - preenchimento automático de endereço pelo ViaCEP
 * Consulta: https://viacep.com.br/ws/{cep}/json/
 *
 * Como usar em um formulário de endereço:
 *   <input data-viacep="cep" ...>          campo do CEP (aceita "00000-000" ou "00000000")
 *   <input data-viacep="logradouro" ...>   rua
 *   <input data-viacep="numero" ...>       número (o ViaCEP não devolve; só recebe o foco)
 *   <input data-viacep="bairro" ...>
 *   <input data-viacep="cidade" ...>
 *   <input data-viacep="estado" ...>       sigla (UF)
 *   <small data-viacep-status></small>     opcional: mensagens de "buscando", erro etc.
 *
 * Os campos são procurados dentro do mesmo <form> do CEP.
 * O script NÃO altera o valor digitado no CEP, então convive com a máscara
 * "00000-000" que já existe no perfilComprador.js.
 */
(function () {
    "use strict";

    const URL_VIACEP = "https://viacep.com.br/ws/";

    // campo do formulário -> propriedade devolvida pelo ViaCEP
    const MAPA_CAMPOS = {
        logradouro: "logradouro",
        bairro: "bairro",
        cidade: "localidade",
        estado: "uf"
    };

    const CORES_STATUS = {
        erro: "#b3261e",
        ok: "#3d7048"
    };

    function somenteDigitos(valor) {
        return String(valor || "").replace(/\D/g, "").slice(0, 8);
    }

    // Devolve os dados do ViaCEP. Erros:
    //   "naoEncontrado" -> CEP inexistente ou inválido
    //   "rede"          -> sem conexão / ViaCEP fora do ar
    async function buscarCep(cep, sinal) {

        let resposta;

        try {
            resposta = await fetch(URL_VIACEP + cep + "/json/", { signal: sinal });
        } catch (erro) {
            if (erro.name === "AbortError") throw erro;
            const falha = new Error("Não foi possível consultar o CEP. Preencha o endereço manualmente.");
            falha.tipo = "rede";
            throw falha;
        }

        let dados = null;

        if (resposta.ok) {
            try {
                dados = await resposta.json();
            } catch (erro) {
                dados = null;
            }
        }

        // 400 = formato inválido; { "erro": true } = CEP inexistente
        if (!dados || dados.erro) {
            const falha = new Error("CEP não encontrado. Confira os números.");
            falha.tipo = "naoEncontrado";
            throw falha;
        }

        return dados;
    }

    function configurar(campoCep) {

        if (!campoCep || campoCep.dataset.viacepPronto) return;
        campoCep.dataset.viacepPronto = "true";

        const formulario = campoCep.form || campoCep.closest("form") || document;
        const status = formulario.querySelector("[data-viacep-status]");
        const textoPadraoStatus = status ? status.textContent : "";

        let controladorAtual = null;
        let ultimoCepBuscado = "";

        function campo(tipo) {
            return formulario.querySelector('[data-viacep="' + tipo + '"]');
        }

        function mostrarStatus(texto, tipo) {
            if (!status) return;
            status.textContent = texto || textoPadraoStatus;
            status.style.color = CORES_STATUS[tipo] || "";
        }

        function travarCampos(travar) {
            campoCep.setAttribute("aria-busy", travar ? "true" : "false");
            Object.keys(MAPA_CAMPOS).forEach(function (tipo) {
                const elemento = campo(tipo);
                if (elemento) elemento.readOnly = travar;
            });
        }

        function limpar() {
            if (controladorAtual) controladorAtual.abort();
            controladorAtual = null;
            ultimoCepBuscado = "";
            travarCampos(false);
            campoCep.setCustomValidity("");
            mostrarStatus("");
        }

        function preencher(dados) {

            Object.keys(MAPA_CAMPOS).forEach(function (tipo) {
                const elemento = campo(tipo);
                if (!elemento) return;

                let valor = dados[MAPA_CAMPOS[tipo]] || "";
                if (tipo === "estado") valor = valor.toUpperCase();

                elemento.value = valor;
                // avisa outros scripts (máscaras, validações) que o valor mudou
                elemento.dispatchEvent(new Event("input", { bubbles: true }));
            });

            const rua = campo("logradouro");
            const numero = campo("numero");

            // CEP geral de cidade pequena: o ViaCEP não informa rua nem bairro
            if (!dados.logradouro && rua) {
                mostrarStatus("CEP geral da cidade: informe a rua e o bairro.", "ok");
                rua.focus();
                return;
            }

            mostrarStatus("Endereço encontrado. Confira e informe o número.", "ok");
            if (numero && !numero.value) numero.focus();
        }

        async function consultar(cep) {

            if (controladorAtual) controladorAtual.abort();

            const controlador = new AbortController();
            controladorAtual = controlador;
            ultimoCepBuscado = cep;

            mostrarStatus("Buscando endereço...");
            travarCampos(true);
            campoCep.setCustomValidity("");

            try {

                const dados = await buscarCep(cep, controlador.signal);
                if (controlador.signal.aborted) return;
                preencher(dados);

            } catch (erro) {

                if (erro.name === "AbortError") return;

                mostrarStatus(erro.message, "erro");

                // CEP inexistente bloqueia o envio (reportValidity);
                // falha de rede não, para o endereço poder ser digitado à mão
                if (erro.tipo === "naoEncontrado") {
                    campoCep.setCustomValidity("CEP não encontrado.");
                }

            } finally {

                // só destrava se nenhuma busca mais nova começou nesse meio-tempo
                if (controladorAtual === controlador) travarCampos(false);
            }
        }

        campoCep.addEventListener("input", function () {

            const digitos = somenteDigitos(campoCep.value);

            campoCep.setCustomValidity("");

            if (digitos.length < 8) {
                if (ultimoCepBuscado || controladorAtual) limpar();
                return;
            }

            if (digitos !== ultimoCepBuscado) consultar(digitos);
        });

        campoCep.addEventListener("blur", function () {
            const digitos = somenteDigitos(campoCep.value);
            if (digitos.length > 0 && digitos.length < 8) {
                mostrarStatus("Informe os 8 dígitos do CEP.", "erro");
            }
        });

        // ao fechar o modal (Cancelar, X, Esc ou clique fora), zera tudo
        const dialogo = campoCep.closest("dialog");
        if (dialogo) dialogo.addEventListener("close", limpar);

        // formulario.reset() também limpa o estado da busca
        if (formulario.tagName === "FORM") formulario.addEventListener("reset", limpar);
    }

    function configurarTodos(raiz) {
        (raiz || document).querySelectorAll('[data-viacep="cep"]').forEach(configurar);
    }

    // permite ligar o ViaCEP em formulários criados depois pelo JavaScript
    window.CafezinViaCep = {
        configurar: configurar,
        configurarTodos: configurarTodos,
        buscarCep: buscarCep
    };

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", function () { configurarTodos(); });
    } else {
        configurarTodos();
    }
})();
