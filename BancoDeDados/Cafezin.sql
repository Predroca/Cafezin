-- drop database cafezin;
CREATE DATABASE Cafezin;
USE Cafezin;

CREATE TABLE Usuario (
    cod_usuario INT PRIMARY KEY auto_increment,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    nome VARCHAR(100) NOT NULL,
    tipo_usuario ENUM('Admin','Comprador','Loja','Entregador') NOT NULL,
    telefone VARCHAR(20),
    foto_url VARCHAR(255)
);

CREATE TABLE Comprador (
    cod_comprador INT PRIMARY KEY auto_increment,
    cpf CHAR(11) NOT NULL,
    data_nasc DATE,
    sexo CHAR(1) CHECK (sexo in ('M', 'F')),
    cod_usuario INT NOT NULL,

    FOREIGN KEY (cod_usuario)
        REFERENCES Usuario(cod_usuario)
);

CREATE TABLE Endereco (
    cod_endereco INT PRIMARY KEY auto_increment,
    nome_logradouro VARCHAR(100) NOT NULL,
    numero VARCHAR(10),
    bairro VARCHAR(50),
    cidade VARCHAR(50),
    estado CHAR(2),
    cep CHAR(8)
);

CREATE TABLE Comprador_Endereco (
    cod_comp_end INT PRIMARY KEY auto_increment,
    cod_comprador INT NOT NULL,
    cod_endereco INT NOT NULL,

    FOREIGN KEY (cod_comprador)
        REFERENCES Comprador(cod_comprador),

    FOREIGN KEY (cod_endereco)
        REFERENCES Endereco(cod_endereco)
);

CREATE TABLE Pagamento(
    cod_pagamento INT PRIMARY KEY auto_increment,
    tipo ENUM('PIX','Boleto','Cartão','Dinheiro','Transferência') NOT NULL,
    data datetime
);

CREATE TABLE Entregador (
    cod_entregador INT PRIMARY KEY auto_increment,
    cpf CHAR(11) NOT NULL,
    data_nasc DATE,
    cnh VARCHAR(20),
    cod_pagamento INT NOT NULL,
    cod_usuario INT NOT NULL,

    FOREIGN KEY (cod_usuario)
        REFERENCES Usuario(cod_usuario),

    FOREIGN KEY (cod_pagamento)
        REFERENCES Pagamento(cod_pagamento)
);

CREATE TABLE Categoria (
    cod_categoria INT PRIMARY KEY auto_increment,
    nome_categoria VARCHAR(255)
);

CREATE TABLE Loja (
    cod_loja INT PRIMARY KEY auto_increment,
    cnpj CHAR(14) NOT NULL,
    horario_abertura time,
    horario_fecha time,
    cod_endereco INT NOT NULL,
    cod_usuario INT NOT NULL,

    FOREIGN KEY (cod_endereco)
        REFERENCES Endereco(cod_endereco),

    FOREIGN KEY (cod_usuario)
        REFERENCES Usuario(cod_usuario)
);

CREATE TABLE LojaFavorita (
    cod_favorito INT PRIMARY KEY auto_increment,
    cod_loja INT NOT NULL,
    cod_comprador INT NOT NULL,

    FOREIGN KEY (cod_loja) REFERENCES Loja(cod_loja),
    FOREIGN KEY (cod_comprador) REFERENCES Comprador(cod_comprador),
    UNIQUE (cod_comprador, cod_loja)
);

CREATE TABLE Pedido (
    cod_pedido INT PRIMARY KEY auto_increment,
    data_pedido DATETIME NOT NULL,

    valor_frete DECIMAL(10,2),
    valor_total DECIMAL(10,2),
    status ENUM('Pendente','Em preparo','Em andamento','Entregue','Cancelado') NOT NULL DEFAULT 'Pendente',
    cod_comprador INT NOT NULL,
    cod_loja INT NOT NULL,
    cod_end_entrega INT NOT NULL,
    cod_pagamento INT NOT NULL,

    FOREIGN KEY (cod_comprador)
        REFERENCES Comprador(cod_comprador),

    FOREIGN KEY (cod_loja)
        REFERENCES Loja(cod_loja),

    FOREIGN KEY (cod_end_entrega)
        REFERENCES Endereco(cod_endereco),

    FOREIGN KEY (cod_pagamento)
        REFERENCES Pagamento(cod_pagamento)
);

CREATE TABLE Produto (
    cod_produto INT PRIMARY KEY auto_increment,
    cod_loja INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL,
    disponibilidade BOOLEAN,
    cod_categoria INT NULL,
    foto_url VARCHAR(255),

    FOREIGN KEY (cod_loja)
        REFERENCES Loja(cod_loja),

    FOREIGN KEY (cod_categoria)
        REFERENCES Categoria(cod_categoria)
);

CREATE TABLE ItemPedido (
    cod_item INT PRIMARY KEY auto_increment,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,

    cod_pedido INT NOT NULL,
    cod_produto INT NOT NULL,

    FOREIGN KEY (cod_pedido)
        REFERENCES Pedido(cod_pedido),

    FOREIGN KEY (cod_produto)
        REFERENCES Produto(cod_produto)
);

CREATE TABLE Entrega (
    cod_entrega INT PRIMARY KEY auto_increment,
    distancia DECIMAL(10,2),
    data_saida DATETIME,
    data_entrega DATETIME,
    status ENUM('Aguardando','Em rota','Concluída','Cancelada') NOT NULL DEFAULT 'Aguardando',

    cod_pedido INT NOT NULL,
    cod_entregador INT NOT NULL,

    FOREIGN KEY (cod_pedido)
        REFERENCES Pedido(cod_pedido),

    FOREIGN KEY (cod_entregador)
        REFERENCES Entregador(cod_entregador)
);

CREATE TABLE AvaliacaoEntregador (
    cod_avaliacao_entregador INT PRIMARY KEY auto_increment,
    data DATE,
    descricao TEXT,
    nota INT,
    horario TIME,

    cod_pedido INT NOT NULL,

    FOREIGN KEY (cod_pedido)
        REFERENCES Pedido(cod_pedido)
);

CREATE TABLE AvaliacaoLoja (
    cod_avaliacao_loja INT PRIMARY KEY auto_increment,
    data DATE,
    descricao TEXT,
    nota INT,
    horario TIME,

    cod_pedido INT NOT NULL,

    FOREIGN KEY (cod_pedido)
        REFERENCES Pedido(cod_pedido)
);

CREATE TABLE AvaliacaoProduto (
    cod_avaliacao_produto INT PRIMARY KEY auto_increment,
    data DATE,
    descricao TEXT,
    nota INT,
    horario TIME,

    cod_produto INT NOT NULL,
    cod_comprador INT NOT NULL,

    FOREIGN KEY (cod_produto)
        REFERENCES Produto(cod_produto),

    FOREIGN KEY (cod_comprador)
        REFERENCES Comprador(cod_comprador)
);

CREATE TABLE ProdutoPopularidade (
    cod_produto INT PRIMARY KEY,
    total_vendido INT NOT NULL DEFAULT 0,
    atualizado_em DATETIME NOT NULL,
    FOREIGN KEY (cod_produto) REFERENCES Produto(cod_produto)
);

CREATE TABLE LojaPopularidade (
    cod_loja INT PRIMARY KEY,
    total_vendido INT NOT NULL DEFAULT 0,
    atualizado_em DATETIME NOT NULL,
    FOREIGN KEY (cod_loja) REFERENCES Loja(cod_loja)
);


-- =========================================================
-- USUARIO
-- (1-5: compradores | 6-8: entregadores | 9-11: donos de loja | 12: admin)
-- 13-17 entregadores | 18-26 donos de loja | 27-31 compradores
-- Usuários 1-12 mantidos igual como antes. Senhas dos novos usuários (13-31) seguem
-- o mesmo formato ( bruno.carvalho123, padaria.estreladourada123, gabriel.martins123 etc.).
-- =========================================================
INSERT INTO Usuario (email, senha, nome, tipo_usuario, telefone, foto_url) VALUES
('joao.silva@email.com', 'scrypt:32768:8:1$9eN0zol7OblD6rrx$9b5b73790de84492ad61e48163c50c1c9e3af2159273cd5fdecad9ec1ef45d85a6295c73fa3d12f99d429343aeb7d5afd4f93f0fc66cf5a0e633014f3022fdeb', 'João Silva', 'Comprador', '32991027384', '/uploads/usuarios/82a6b341e7394b7c830fe298f1d985c8.jpg'),
('maria.souza@email.com', 'scrypt:32768:8:1$A9O17HTDRSsNm2Qg$2f047ab698200bf2d632a034769e5aef6169570a7bca77f5e2d47600cfe686a5d88d0c9b3a5bd40064204f5843b3b1280860c653a561296d59e24dcdbd2ee4ad', 'Maria Souza', 'Comprador', '32992348821', NULL),
('carlos.lima@email.com', 'scrypt:32768:8:1$zVaPz5qYU1y1RlmZ$64eb2297c8207eec638060290e231d0c5f6f5dc0a411d3853cd1b063de8681456879f1e405cdf2369e3118e274b5229c3e924545714a34254bc2bf624e3f47f8', 'Carlos Lima', 'Comprador', '32993451167', NULL),
('ana.pereira@email.com', 'scrypt:32768:8:1$spJ5UpbWyFo8r3FO$7ac8c4c4a4c64b7f482c4efaad4e60e9b6c162e345b691942da9858916c6ba65267a815ccd1e4d06a7666d56b0b232118ca4db5f2f3cb7dee5839e369533992a', 'Ana Pereira', 'Comprador', '32994567290', NULL),
('pedro.santos@email.com', 'scrypt:32768:8:1$dn6tfq8bWl0BxhKB$e9161d1ba38a3fd13223650736df3cf30e19eebd469c2976122784749eaa9481652b51ff097082355a610b01f03d726b210663b5f5ce8a38bddeb263d6adc5b7', 'Pedro Santos', 'Comprador', '32995673345', NULL),
('lucas.oliveira@email.com', 'scrypt:32768:8:1$5JmkvptqbJK16zz6$334828d83cdcc313f51972635887ae1b3012331054c5b02d1e6e2a55e5203eccb8b573cb84cc7ae9c28b7cebe9238ffc859e6f19f6a0da1fdd20953192630b9c', 'Lucas Oliveira', 'Entregador', '32988112234', NULL),
('fernanda.costa@email.com', 'scrypt:32768:8:1$TYbVYkkFbmCeKm2T$a7986bcc642c793bd0282a41fb7753b31a5e7380e8918a837c232b69c9f1884d8ceecde348931b6f4d82f3faab1be1eed94669dbdaa2d2476362fa4c279dd20d', 'Fernanda Costa', 'Entregador', '32987229981', NULL),
('rafael.almeida@email.com', 'scrypt:32768:8:1$TwCMjLoNHaTAmOFe$8ff618bf2f7be522c7d3a2bd00f3dd57625364ff5c40a76d28a3776652269cbde68e9224828d19fba9c41b33610c8dc9736ee220dc6a727183b2a411a4eac3f2', 'Rafael Almeida', 'Entregador', '32986334456', NULL),
('contato@cafeteriadorenata.com', 'scrypt:32768:8:1$DWIQqJKGrD1vkfLN$b92d0b447449cfd1733b9e3f0cc9f7cbe72463d5e4784560e7b97a6d3ae2114b5f68022a93ca51a74fabb873567a47c5b378958578126017aee733938c358889', 'Cafeteria da Renata', 'Loja', '32337122885', NULL),
('contato@padariabomgosto.com', 'scrypt:32768:8:1$mAGz7e4S0nVhlCAc$b1d352c8fbb0033db55f16f8fdee8e79fb656476ffc30331e898d975222e4a62131f5c449b840b161e101e778ec8e2805ae8f04e4ba524722d1c9dba09bbd08b', 'Padaria Bom Gosto', 'Loja', '32337255410', NULL),
('contato@docedecasa.com', 'scrypt:32768:8:1$RcFXefnKT8BcEOtd$8f29cb30f44de1001e606177ce3c4f5133b675302844bed76d49789ebe2a20440f86dfbb7885fb83e10596c8e1e183aca248436aae602ba94bf60a272b019ee2', 'Doce de Casa', 'Loja', '32337390877', NULL),
('admin@cafezin.com', 'scrypt:32768:8:1$BDRpp1j6SsyiiFWG$f34ba0d55bd15c6188b7f8948218980540c49ce1500ad907b24165c14d3c3a1ca6c57c3e0d18c2f5072ef42847b0f1a5cfb72609607fc24f255b8707df7ea39c', 'Administrador Cafezin', 'Admin', NULL, NULL),
('bruno.carvalho@email.com', 'scrypt:32768:8:1$hrEi2lRQzpjnhDXm$997c7c863e29a2d008c1a24dea588e8b15c663fa325b354e5224d38250cb96875932341a76a44be61e0dba95d6800fe6cbf774881d4013bf3d28dfab9ec95130', 'Bruno Carvalho', 'Entregador', '32988445566', NULL),
('diego.martins@email.com', 'scrypt:32768:8:1$fl5kY5RMO58Ze4tl$13eef9a9ba689ea8031ece6ccf31028200eb63fc6bcc265bb343abdc83c48922bfdfce558ca5ded7362d632184905b6dd097a41596444ac763e7d59ad06f0ed6', 'Diego Martins', 'Entregador', '32987556677', NULL),
('juliana.ferreira@email.com', 'scrypt:32768:8:1$4FS0UiwZHDkv5FcO$2e6bfe60738f82975ebb239fc2e4ca261c86711272c1e20a4cfac6d504ec676f7df133e717545c3b4a05dc9dcf589d56f02fb9c4abb16cb228d4342c8725f01d', 'Juliana Ferreira', 'Entregador', '32986667788', NULL),
('thiago.rocha@email.com', 'scrypt:32768:8:1$3y2jJbNc3k9fjXR5$ea319ed312121c729baceaecefd892befa878d582848a2f7b3d0cdb37e33938a3cfed6971db45bdb1c6d5781843cbc41715216ebaab3320ed3d457164a528c17', 'Thiago Rocha', 'Entregador', '32985778899', NULL),
('camila.nunes@email.com', 'scrypt:32768:8:1$sIqsGmtmSr64KDp0$d45f71c9c291f62f861603446ddb30184975608de0618aa4a17c430aae2d7c070ecb9da993c089a1d0c7f41f8ba3b32559e9d4558123f7fb848e9566aeb0e922', 'Camila Nunes', 'Entregador', '32984889900', NULL),
('contato@padariaestreladourada.com', 'scrypt:32768:8:1$kATYZMWCJr4PNAAi$c1eb497c4c2b905938b5e0e9c7c514c0c588fcbb4e2e84d8be489b82c22139ac101dabcccc882b81fa2a40f533e44a016a78a51ae7e2bba7919fb89a061d67a5', 'Padaria Estrela Dourada', 'Loja', '32337411223', NULL),
('contato@cafeteriatrilhoreal.com', 'scrypt:32768:8:1$PTQCqnF9peePLmZ7$82abbcbe951bf0f618fd8173f9d1160255645ca6ec7d87156d5184c8c1a53836a02570f36da615e68cc3bb6cb7a36916af1329d361fd8025f818cf6ff67a9e54', 'Cafeteria Trilho Real', 'Loja', '32337522334', NULL),
('contato@docesabormineiro.com', 'scrypt:32768:8:1$7KAucySgT1PmXF1R$d7c6cbb068ab55c3159d3c4651544910608dc89712fdf5175fc7674a43227d092f6e1a09c02435dcd2319b8514bfd93919fe33da63498680ca2a844aee39272c', 'Doceria Sabor Mineiro', 'Loja', '32337633445', NULL),
('contato@point33burguer.com', 'scrypt:32768:8:1$yXOxOw2Xtg06SL0K$a2158adb1c59fac23bef5645c3bfc8bbae010cdcbb7b49615d45c035b9b7a25f26e5151385325582123b0ab3be15cb5e91a231031f04e4b2b1df4704d58b3080', 'Hamburgueria Point 33', 'Loja', '32337744556', NULL),
('contato@gelatoreal.com', 'scrypt:32768:8:1$VWSjGlzusrq9yAK4$5adadcc170926489df42c222cf839ffb6876f9a7cb121edc62376dd0618240d6a0495af7736426e651570b7f22c9ec7b0adf57c27357c45064cf5242e7e25ac6', 'Sorveteria Gelato Real', 'Loja', '32337855667', NULL),
('contato@theatrocafe.com', 'scrypt:32768:8:1$zwPIsABtO6adKWf9$84149db0467d1f1207b9558162cf6f12b5b59c6b08601cfd1bcc588c0749dc65468017d4c5cb96e61bc4bb432a3b0c442657135140665e223f56bace261a6a23', 'Theatro Café', 'Loja', '32337966778', NULL),
('contato@paonosso.com', 'scrypt:32768:8:1$eG5SJlws5qw0YsY6$33134266039948ba8a809f48732aee893c9439be3f4cdadcbb19b0303310bd0470f45886aa03dbef20fb57c0b9da59c205eff0272bff168add99a29adc98f0d0', 'Pão Nosso', 'Loja', '32338077889', NULL),
('contato@doceencanto.com', 'scrypt:32768:8:1$aG6xrLhzlp7PZvrV$a1a529322db80c4ff8b95dbeba78277877e1e9bd619a4ce00ff1a980c8d3fd4db97bb9d60e87d17e19bc4cf884b1c65990b103b8e8ab9aea5d22bf99c57a4a71', 'Confeitaria Doce Encanto', 'Loja', '32338188990', NULL),
('contato@emporiodasbebidas.com', 'scrypt:32768:8:1$hc59cvPqOlgxnOoB$2c0493a2c85c44096f1988ea526d6ae05127698b04fca1ad97c3aa1233093657e7ad7e95adb00077688353421d4ab431767e27f5ed4c8d928f69b3245966295c', 'Empório das Bebidas', 'Loja', '32338299001', NULL),
('gabriel.martins@email.com', 'scrypt:32768:8:1$CjYUwQfrxYMsARmV$79c3b87067e3ad2f0b7d3c911411e9472d875e382246f8c0e14c3b4a3fa62b53063305b4ed624fe3a21dd5bcea869822455f24abf1bcb3eb85240e3c536ebd00', 'Gabriel Martins', 'Comprador', '32996784511', NULL),
('isabela.rocha@email.com', 'scrypt:32768:8:1$f3ZnA53To4ebWbp6$f9fdf756967d4a578e7f2967788e0a4f223794a5f68c2becd9c14387efc28792e8546c3e88552ccbf021bc0e2a5ca1dc50f15b0520b23d45c736e73c0fb105b7', 'Isabela Rocha', 'Comprador', '32997895622', NULL),
('matheus.correia@email.com', 'scrypt:32768:8:1$awDo4sSwNQjgy0Km$5f86c2034fbeae5e3ec879b0097954c0b41f1485b5f193fe80d3ee577d3edc0f70a58a8dab93d3c582f37f9c39fd10b41f6dfbc85c5eb7630c577cad2840c2e8', 'Matheus Correia', 'Comprador', '32998906733', NULL),
('larissa.andrade@email.com', 'scrypt:32768:8:1$mqpf5u7iLZ2qVkaa$a2985d7e207f2d5dae3ede6f41cb978994814937b8a85aaddad03929f4f6c36ec8215f87b481576e19511b44cf60b8f811a1976486d5e5bc1bd3f45fc26b1221', 'Larissa Andrade', 'Comprador', '32999017844', NULL),
('vinicius.teixeira@email.com', 'scrypt:32768:8:1$OH5VejrRypwD5Z3D$e4d84a5bc0d13e78ae8bd81aa5db43387deefcf0e66ac483a97a47c1dfd4dbdbbff510f52c3a44b6272cba5fc71b752bff65dd129151b98fefc7df222c984f34', 'Vinicius Teixeira', 'Comprador', '32990128955', NULL),
-- ==LOJAS 
('contato@lecrocant.com', 'K7M1EvmP', 'Le Crocant', 'Loja', '34999900094', '/uploads/usuarios/626f41a8-e133-494e-b184-813904b89388.png'),
('contato@bistrogato.com', 'd361c0XT', 'Bistrô Gatô', 'Loja', '34984432183', '/uploads/usuarios/1adb40e0-2f07-4823-9254-951282b2253e.png'),
('contato@kantine.com', 'jbb26CNu', 'Kantine Matriz', 'Loja', '34996787881', '/uploads/usuarios/99ed96c5-f0f4-4c9d-b26c-d7a9e05214c5.png'),
('contato@domfarina.com', 'rnv8F6jT', 'Casa Dom Farina', 'Loja', '34991540004', '/uploads/usuarios/86d9fe49-bd9a-48fd-92d6-7fd159f6563d.png'),
('contato@donabaunilha.com', 'CDrcdcl7', 'Dona Baunilha', 'Loja', '34999440459', '/uploads/usuarios/33b22caa-bc1c-49ce-810d-809121bcb34a.png'),
('contato@cafeeprosa.com', 'nqPnp2v0', 'Café e Prosa', 'Loja', '34984473970', '/uploads/usuarios/93518556-b21b-41a8-a7a6-560009d2632d.jpg'),
('contato@insomnia.com', 'X183o8aR', 'Insomnia Café & Lounge', 'Loja', '3432267701', '/uploads/usuarios/21acddd7-52fd-4716-9bb6-3a7d5aa66ace.png'),
('contato@tortini.com', '3aT3RHqJ', 'Tortini', 'Loja', '34999795169', '/uploads/usuarios/f2166aad-144b-4ae4-8124-32a81c15a349.png'),
('contato@mendels.com', 't2VXacNF', 'Mendel''s Confeitaria e Café', 'Loja', '34998690123', '/uploads/usuarios/dc556a78-f7e0-498e-a8a7-3815b522ebae.jpg'),
('contato@cosycoffee.com', 'J3D1TOot', 'CosyCoffee', 'Loja', '34998142569', '/uploads/usuarios/43835e76-d363-4f4a-844c-7545c9ee519f.png'),
('contato@cafemineiroblessed.com', 'aQp7g2Ji', 'Café Mineiro Blessed', 'Loja', '3432147005', '/uploads/usuarios/2539ded5-5fa5-4212-8284-b74f8e3c94d5.jpg'),
('contato@villafinotti.com', '18cDOtfW', 'Villa Finotti', 'Loja', '3430460060', '/uploads/usuarios/494e05ac-7660-47b5-8d4c-1080b7bedd37.png'),
('contato@clubcafe.com', 'WTmAKcx5', 'Club Café', 'Loja', '34991917461', '/uploads/usuarios/bf197c96-3ac2-4eee-bcd1-bf166d6ccc46.jpg'),
('contato@favadoceria.com', '0TgRJSQ4', 'Fava Doceria', 'Loja', '34991635721', '/uploads/usuarios/843019da-f4d9-4a68-b797-443bcecbce7c.jpeg'),
('contato@mundocafe.com', 'muC6V9ri', 'Mundo Café', 'Loja', '3432315218', '/uploads/usuarios/f48e78a8-6248-4862-82bf-e62107301095.png'),
('contato@villacapoli.com', 'qGyv0tqO', 'Villa Capoli', 'Loja', '34999660225', '/uploads/usuarios/93be3bb9-878b-46a3-9371-d8a8f176bb00.png'),
('contato@vozzuca.com', 'v7gXq05e', 'Vozzuca', 'Loja', '3432176823', '/uploads/usuarios/2d987e30-d2e5-46e1-a1f3-cd9072a44c48.png'),
('contato@babuska.com', 'GPjkhv8T', 'Babuska', 'Loja', '3432100808', '/uploads/usuarios/979c3943-1155-4d0b-bcb5-32b77923c191.png'),
('contato@villacarioca.com', 'fDVQY3BE', 'Villa Carioca', 'Loja', '3432214158', '/uploads/usuarios/8883890b-293a-4de9-bdc5-3410caf4dde9.jpg'),
('contato@deliciart.com', 'sl1dQNaH', 'Deliciart', 'Loja', '34998728805', '/uploads/usuarios/58e3177f-5dd9-488c-9839-f4554e588237.png'),
('contato@bellaparis.com', 'tJCr2VYB', 'Bella Paris', 'Loja', '3432555333', '/uploads/usuarios/f707ebaf-bdb3-4462-8174-12b5413a1feb.png'),
('contato@casatres.com', 'NbE8Z7w9', 'Casa Três', 'Loja', '34984191379', '/uploads/usuarios/0acb1d3e-ed58-4714-9f11-1d3d78f625e1.jpg'),
('contato@flordeminas.com', 'Kr0jOSxx', 'Bakery Flor de Minas', 'Loja', '3432373642', '/uploads/usuarios/9b7fc577-54d2-4372-85c8-8d57f9ca93f1.png'),
('contato@vienapaes.com', 'e2xofTBX', 'Viena Pães', 'Loja', '34991328500', '/uploads/usuarios/54268859-d119-48f8-ba16-8744c5c87271.jpg'),
('contato@affinis.com', '1I5SEaRc', 'Affinis', 'Loja', '3433068401', '/uploads/usuarios/bf9a32e4-418c-454e-824b-27ee440b4a87.png'),
('contato@nossosabor.com', 'I4lQ9lIa', 'Nosso Sabor', 'Loja', '34996706469', '/uploads/usuarios/fe3a96c9-0707-4040-988c-1d662a02a124.jpg'),
('contato@votereza.com', 'Hqb5nl2e', 'Vó Tereza', 'Loja', '34996666445', '/uploads/usuarios/cfde36cf-8eec-4b04-a827-38c84870c734.jpg'),
('contato@tocadospaes.com', 'qSMq5I62', 'Toca dos Pães', 'Loja', '34999616952', '/uploads/usuarios/ab7cdb55-ece1-4342-a251-82b2e75d2b9c.jpg'),
('contato@sublime.com', '4AvzWJwU', 'Sublime Cafeteria', 'Loja', '34998885240', '/uploads/usuarios/ee8e2c09-1cc8-4314-bf88-02d6f9eb0fe6.png');

-- =========================================================
-- ENDERECO
-- =========================================================
INSERT INTO Endereco (nome_logradouro, numero, bairro, cidade, estado, cep) VALUES
('Rua das Flores', '120', 'Centro', 'São João del Rei', 'MG', '36300000'),
('Avenida Brasil', '450', 'Fábricas', 'São João del Rei', 'MG', '36301000'),
('Rua Getúlio Vargas', '78', 'São Dimas', 'São João del Rei', 'MG', '36302000'),
('Rua XV de Novembro', '33', 'Centro', 'São João del Rei', 'MG', '36303000'),
('Rua Padre José Maria Xavier', '210', 'Colônia do Marçal', 'São João del Rei', 'MG', '36304000'),
('Avenida Presidente Tancredo Neves', '900', 'Vila Belo Horizonte', 'São João del Rei', 'MG', '36305000'),
('Rua Santo Antônio', '15', 'Matosinhos', 'São João del Rei', 'MG', '36306000'),
('Rua Tiradentes', '502', 'Centro', 'São João del Rei', 'MG', '36307000'),
('Rua Bahia', '65', 'Centro', 'São João del Rei', 'MG', '36300050'),
('Avenida Hermílio Alves', '300', 'Fábricas', 'São João del Rei', 'MG', '36301050'),
('Rua Otoni Silva', '22', 'São Dimas', 'São João del Rei', 'MG', '36302050'),
('Rua São José', '150', 'Colônia do Marçal', 'São João del Rei', 'MG', '36304050'),
('Avenida Tancredo Neves', '1100', 'Vila Belo Horizonte', 'São João del Rei', 'MG', '36305050'),
('Rua Barão de São João del Rei', '40', 'Matosinhos', 'São João del Rei', 'MG', '36306050'),
('Praça Frei Orlando', '10', 'Centro', 'São João del Rei', 'MG', '36300080'),
('Rua Ribeiro Bastos', '210', 'Fábricas', 'São João del Rei', 'MG', '36301080'),
('Rua Cel. José Maria de Alkmin', '77', 'São Dimas', 'São João del Rei', 'MG', '36302080'),
('Rua Cel. Passos', '300', 'Centro', 'São João del Rei', 'MG', '36300100'),
('Avenida Beira Rio', '88', 'Fábricas', 'São João del Rei', 'MG', '36301100'),
('Rua Dom Pedro II', '145', 'São Dimas', 'São João del Rei', 'MG', '36302100'),
('Rua Padre Toledo', '62', 'Colônia do Marçal', 'São João del Rei', 'MG', '36304100'),
('Rua Prefeito Alaor Prata', '210', 'Vila Belo Horizonte', 'São João del Rei', 'MG', '36305100'),
-- == ENDEREÇO DAS LOJAS
('Avenida João Pinheiro', '3088', 'Brasil', 'Uberlândia', 'MG', '38400714'),
('Rua dos Carrijos', '445', 'Saraiva', 'Uberlândia', 'MG', '38408054'),
('Avenida Getúlio Vargas', '1846', 'Daniel Fonseca', 'Uberlândia', 'MG', '38400329'),
('Rua Otília Souza Oliveira', '270', 'Morada da Colina', 'Uberlândia', 'MG', '38411006'),
('Rua Duque de Caxias', '998', 'Lídice', 'Uberlândia', 'MG', '38400144'),
('Avenida Vasconcelos Costa', '1053', 'Martins', 'Uberlândia', 'MG', '38400448'),
('Rua dos Pardais', '195', 'Cidade Jardim', 'Uberlândia', 'MG', '38412108'),
('Avenida Landscape', '2115', 'Jardim Sul', 'Uberlândia', 'MG', '38411694'),
('Rua Paraúna', '61', 'Saraiva', 'Uberlândia', 'MG', '38408024'),
('Rua Jamil Tannús', '320', 'Lídice', 'Uberlândia', 'MG', '38400134'),
('Avenida Belarmino Cotta Pacheco', '1260', 'Santa Mônica', 'Uberlândia', 'MG', '38408168'),
('Rua José Paes de Almeida', '500', 'Santa Mônica', 'Uberlândia', 'MG', '38408140'),
('Avenida dos Vinhedos', '1100', 'Jardim Karaíba', 'Uberlândia', 'MG', '38411215'),
('Avenida Francisco Galassi', '1450', 'Morada da Colina', 'Uberlândia', 'MG', '38411149'),
('Rua Souza Costa', '151', 'Tabajaras', 'Uberlândia', 'MG', '38400232'),
('Avenida Uirapuru', '1381', 'Cidade Jardim', 'Uberlândia', 'MG', '38412166'),
('Rua Carajás', '384', 'Lídice', 'Uberlândia', 'MG', '38400074'),
('Avenida João Pinheiro', '1758', 'Nossa Senhora Aparecida', 'Uberlândia', 'MG', '38400712'),
('Rua da Carioca', '1095', 'Patrimônio', 'Uberlândia', 'MG', '38411046'),
('Rua Marquês Póvoa', '12', 'Osvaldo Rezende', 'Uberlândia', 'MG', '38400438'),
('Praça Clarinda de Freitas', '143', 'Presidente Roosevelt', 'Uberlândia', 'MG', '38401081'),
('Rua Barão de Camargos', '297', 'Centro', 'Uberlândia', 'MG', '38400160'),
('Avenida Doutor Laerte Vieira Gonçalves', '895', 'Santa Mônica', 'Uberlândia', 'MG', '38408176'),
('Avenida Afonso Pena', '3587', 'Brasil', 'Uberlândia', 'MG', '38400710'),
('Avenida Belarmino Cotta Pacheco', '1166', 'Santa Mônica', 'Uberlândia', 'MG', '38408168'),
('Rua José Agostinho', '267', 'Custódio Pereira', 'Uberlândia', 'MG', '38405196'),
('Rua Olegário Maciel', '255', 'Centro', 'Uberlândia', 'MG', '38400084'),
('Avenida Seme Simão', '481', 'Granada', 'Uberlândia', 'MG', '38410094'),
('Avenida Belarmino Cotta Pacheco', '920', 'Santa Mônica', 'Uberlândia', 'MG', '38408168');


-- =========================================================
-- PAGAMENTO
-- =========================================================
INSERT INTO Pagamento (tipo, data) VALUES
('PIX', '2025-01-10 09:15:00'),
('Cartão', '2025-01-11 12:30:00'),
('Dinheiro', '2025-01-12 18:45:00'),
('Boleto', '2025-01-13 10:50:00'), 
('Transferência', '2025-01-14 14:20:00'),
('PIX', '2025-01-15 19:05:00'),
('PIX', '2025-06-01 10:00:00'),
('Cartão', '2025-06-05 10:00:00'),
('Dinheiro', '2025-07-10 10:00:00'),
('Transferência', '2025-08-02 10:00:00'),
('PIX', '2025-09-15 10:00:00'),
('PIX', '2026-09-22 08:25:00'),
('Cartão', '2026-09-22 12:10:00'),
('Dinheiro', '2026-09-22 14:55:00'),
('Boleto', '2026-09-22 16:35:00'),
('PIX', '2026-09-22 07:05:00'),
('Transferência', '2026-09-22 18:15:00'),
('PIX', '2026-09-23 08:55:00'),
('Cartão', '2026-09-23 10:25:00'),
('Dinheiro', '2026-09-23 11:10:00'),
('PIX', '2026-09-23 11:55:00'),
('Cartão', '2026-09-22 09:40:00'),
('Boleto', '2026-09-23 14:15:00'),
('PIX', '2026-09-23 07:10:00'),
('Cartão', '2026-09-23 07:55:00'),
('Dinheiro', '2026-09-23 09:05:00'),
('PIX', '2026-09-23 09:35:00'),
('Transferência', '2026-09-23 07:25:00'),
('PIX', '2026-09-23 08:40:00'),
('Boleto', '2026-09-23 11:15:00');

-- =========================================================
-- CATEGORIA
-- =========================================================
INSERT INTO Categoria (nome_categoria) VALUES
('Cafés'),
('Pães'),
('Doces'),
('Bebidas'),
('Salgados'),
('Sanduíches'),
('Sorvetes'),
('Chocolates');

-- =========================================================
-- COMPRADOR (cod_usuario 1 a 5)
-- =========================================================
INSERT INTO Comprador (cpf, data_nasc, sexo, cod_usuario) VALUES
('05827194633', '1995-03-14', 'M', 1),
('14926837051', '1998-07-22', 'F', 2),
('23847561092', '1990-11-05', 'M', 3),
('36758291047', '2000-01-30', 'F', 4),
('47869102358', '1988-09-18', 'M', 5),
('91537284066', '1994-02-11', 'M', 27),
('82649175037', '1999-08-27', 'F', 28),
('73758296148', '1987-05-03', 'M', 29),
('64869307259', '1996-12-19', 'F', 30),
('55971428360', '1992-10-08', 'M', 31);

-- =========================================================
-- COMPRADOR_ENDERECO
-- =========================================================
INSERT INTO Comprador_Endereco (cod_comprador, cod_endereco) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 18),
(7, 19),
(8, 20),
(9, 21),
(10, 22);

-- =========================================================
-- ENTREGADOR (cod_usuario 6 a 8 | cod_pagamento 1 a 3)
-- NOVOS: cod_usuario 13 a 17 | cod_pagamento 7 a 11
-- =========================================================
INSERT INTO Entregador (cpf, data_nasc, cnh, cod_pagamento, cod_usuario) VALUES
('58970213467', '1993-05-20', '38452167900', 1, 6),
('69081324578', '1996-08-11', '47563289011', 2, 7),
('70192435689', '1991-12-02', '56674390122', 3, 8),
('81527364095', '1994-04-12', '61784523099', 7, 13),
('92638475106', '1997-09-25', '72895634100', 8, 14),
('63749158027', '1992-02-08', '83906745211', 9, 15),
('74850269138', '1999-06-30', '94017856322', 10, 16),
('85961370249', '1995-11-17', '15128967433', 11, 17);

-- =========================================================
-- LOJA (cod_usuario 9 a 11 | endereços 6 a 8)
-- NOVAS LOJAS: cod_usuario 18 a 26 | endereços 9 a 17
-- =========================================================
INSERT INTO Loja (cnpj,horario_abertura,horario_fecha,cod_endereco,cod_usuario) VALUES
('08765432000156', '07:00:00', '18:00:00', 6, 9),
('19876543000167', '06:30:00', '19:30:00', 7, 10),
('27654398000178', '10:00:00', '20:00:00', 8, 11),
('18452037000185', '06:00:00', '18:00:00', 9, 18),  -- 4: Padaria Estrela Dourada
('27913846000162', '07:30:00', '19:00:00', 10, 19), -- 5: Cafeteria Trilho Real
('39184756000271', '08:00:00', '18:00:00', 11, 20), -- 6: Doceria Sabor Mineiro
('46582917000348', '11:00:00', '23:00:00', 12, 21), -- 7: Hamburgueria Point 33
('58374920000455', '12:00:00', '22:00:00', 13, 22), -- 8: Sorveteria Gelato Real
('61947582000523', '07:00:00', '20:00:00', 14, 23), -- 9: Theatro Café
('73158249000617', '06:30:00', '18:00:00', 15, 24), -- 10: Pão Nosso
('84269371000734', '09:00:00', '19:00:00', 16, 25), -- 11: Confeitaria Doce Encanto
('95371482000819', '08:30:00', '20:00:00', 17, 26), -- 12: Empório das Bebidas
('17521907000107', '06:00:00', '20:30:00', 23, 32), -- 13: Le Crocant
('51656672000190', '14:00:00', '19:00:00', 24, 33), -- 14: Bistrô Gatô
('36968743000105', '08:00:00', '19:00:00', 25, 34), -- 15: Kantine Matriz
('59947157000171', '08:00:00', '18:30:00', 26, 35), -- 16: Casa Dom Farina
('39522579000198', '09:00:00', '19:00:00', 27, 36), -- 17: Dona Baunilha
('65847708000128', '08:30:00', '17:00:00', 28, 37), -- 18: Café e Prosa
('21949887000139', '08:00:00', '17:00:00', 29, 38), -- 19: Insomnia Café & Lounge
('42261828000143', '09:00:00', '19:00:00', 30, 39), -- 20: Tortini
('27097325000190', '13:00:00', '19:00:00', 31, 40), -- 21: Mendel's Confeitaria e Café
(NULL,             '09:00:00', '18:00:00', 32, 41), -- 22: CosyCoffee (CNPJ não localizado)
('13979682000178', '08:30:00', '19:00:00', 33, 42), -- 23: Café Mineiro Blessed
('28936411000102', '12:00:00', '20:00:00', 34, 43), -- 24: Villa Finotti
('63010030000107', '09:00:00', '19:00:00', 35, 44), -- 25: Club Café
('37737654000102', '08:00:00', '20:00:00', 36, 45), -- 26: Fava Doceria
('50208623000122', '08:00:00', '18:00:00', 37, 46), -- 27: Mundo Café
('52764431000128', '14:00:00', '20:00:00', 38, 47), -- 28: Villa Capoli
('07376099000170', '08:00:00', '19:30:00', 39, 48), -- 29: Vozzuca
('19226696000105', '06:00:00', '19:30:00', 40, 49), -- 30: Babuska
('32074565000100', '06:00:00', '22:00:00', 41, 50), -- 31: Villa Carioca
(NULL,             '06:00:00', '19:30:00', 42, 51), -- 32: Deliciart (CNPJ não localizado)
('57848650000109', '06:00:00', '22:00:00', 43, 52), -- 33: Bella Paris
('44617997000107', '08:00:00', '18:00:00', 44, 53), -- 34: Casa Três
('38068934000138', '06:00:00', '20:00:00', 45, 54), -- 35: Bakery Flor de Minas
('35711515000184', '07:00:00', '18:30:00', 46, 55), -- 36: Viena Pães
('31318921000120', '08:00:00', '18:00:00', 47, 56), -- 37: Affinis
('55834973000118', '05:45:00', '18:30:00', 48, 57), -- 38: Nosso Sabor
('25404112000210', '08:00:00', '19:00:00', 49, 58), -- 39: Vó Tereza
('04246541000155', '06:00:00', '19:00:00', 50, 59), -- 40: Toca dos Pães
('37521489000157', '09:00:00', '19:00:00', 51, 60); -- 41: Sublime Cafeteria

INSERT INTO LojaFavorita (cod_loja, cod_comprador) VALUES
(1, 1), (5, 1), (8, 1),
(2, 2), (7, 2), (12, 2),
(3, 3), (6, 3), (9, 3),
(11, 4), (1, 4),
(4, 5), (2, 5),
(1, 6), (5, 6),
(1, 7),
(1, 8), (10, 8),
(7, 9), (9, 9),
(2, 10), (6, 10);

-- =========================================================
-- PRODUTO
-- Loja 1 = Cafeteria da Renata | Loja 2 = Padaria Bom Gosto | Loja 3 = Doce de Casa
-- Loja 4 = Padaria Estrela Dourada | Loja 5 = Cafeteria Trilho Real
-- Loja 6 = Doceria Sabor Mineiro  | Loja 7 = Hamburgueria Point 33
-- Loja 8 = Sorveteria Gelato Real | Loja 9 = Theatro Café
-- Loja 10 = Pão Nosso             | Loja 11 = Confeitaria Doce Encanto
-- Loja 12 = Empório das Bebidas
-- =========================================================
INSERT INTO Produto (cod_loja, nome, descricao, preco, disponibilidade, cod_categoria) VALUES
(1,'Café Expresso','Café expresso tradicional',6.50,1,1,'/uploads/produtos/3775e11585b0495ba1f3c22bb52876b6.jpg'),
(1,'Cappuccino','Cappuccino cremoso com canela',9.00,1,1,'/uploads/produtos/1da050707ec843e9af057972bb130cfe.jpg'),
(1,'Café com Leite','Café com leite quente',7.00,1,1,'/uploads/produtos/9ea80ca5d2024e048154d6d4bde6b562.jpg'),
(1,'Torta de Limão','Fatia de torta de limão',8.50,0,3,''),
(2,'Pão Francês','Pão francês fresquinho, unidade',0.80,1,2,'/uploads/produtos/801329e2b85c414f92c1231d1e759c39.jpg'),
(2,'Pão de Queijo','Pão de queijo mineiro tradicional',3.50,1,2,'/uploads/produtos/4795654bfa864ae88233c8d98a9eb39c.jpg'),
(2,'Croissant','Croissant amanteigado',6.00,1,2,'/uploads/produtos/8810470a8e3b4a14a3a89dcd8e669407.jpg'),
(3,'Brigadeiro','Brigadeiro gourmet, unidade',2.50,1,3,'/uploads/produtos/98c6a214c3e0485ba13385a0441a01c8.jpg'),
(3,'Bolo de Chocolate','Fatia de bolo de chocolate',8.00,1,3,'/uploads/produtos/edb06d5fb68f493385dc6d020a960f97.jpg'),
(3,'Pudim','Pudim de leite condensado',7.50,1,3,'/uploads/produtos/42c74367cd3e4964869d78abf1598c42.jpg'),
(4,'Pão Italiano','Pão italiano de casca crocante, unidade',5.50,1,2,'/uploads/produtos/83deebf768fd41a19a3d42ba34ee883d.jpg'),
(4,'Broa de Fubá','Broa de fubá tradicional mineira',4.00,1,2,''),
(4,'Rosca Doce','Rosca doce recheada com goiabada',12.00,1,2,''),
(4,'Coxinha de Frango','Coxinha de frango cremosa, unidade',6.50,1,5,''),
(4,'Pastel de Queijo','Pastel assado recheado com queijo',7.00,1,5,''),
(4,'Esfirra de Carne','Esfirra aberta de carne temperada',6.00,1,5,''),
(5,'Café Coado','Café coado na hora, xícara',5.00,1,1,'/uploads/produtos/a62e80901709433394e8a64f92326c8b.jpg'),
(5,'Mocaccino','Mistura de café expresso com chocolate',10.50,1,1,''),
(5,'Chá Mate Gelado','Chá mate gelado com limão',6.00,1,4,'img/indexComprador/chamate.jpg'),
(5,'Vitamina de Banana','Vitamina de banana com leite',8.00,1,4,'img/indexComprador/vitaminabanana.jpg'),
(5,'Suco de Laranja Natural','Suco de laranja espremido na hora',7.50,1,4,'img/indexComprador/sucodelaranja.jpg'),
(5,'Água com Gás','Água mineral com gás, 500ml',4.00,1,4,''),
(6,'Doce de Leite','Doce de leite artesanal, pote 300g',15.00,1,3,''),
(6,'Bolo de Fubá com Goiabada','Fatia de bolo de fubá com goiabada derretida',9.00,1,3,''),
(6,'Cocada','Cocada branca cremosa',5.50,1,3,''),
(6,'Ambrosia','Doce mineiro de leite e ovos',6.50,1,3,''),
(6,'Quindim','Quindim tradicional, unidade',5.00,1,3,''),
(6,'Paçoca Gourmet','Paçoca gourmet de amendoim',4.50,1,3,''),
(7,'X-Burguer','Hambúrguer com queijo e molho especial',16.00,1,6,''),
(7,'X-Salada','Hambúrguer com queijo, alface e tomate',18.00,1,6,''),
(7,'X-Bacon','Hambúrguer com queijo e bacon crocante',20.00,1,6,''),
(7,'Misto Quente','Pão, presunto e queijo na chapa',9.00,1,6,''),
(7,'Cachorro-Quente Completo','Cachorro-quente com molho, milho e batata palha',12.00,1,6,''),
(7,'Batata Frita','Porção de batata frita crocante',14.00,1,6,''),
(8,'Picolé de Morango','Picolé artesanal de morango',5.00,1,7,''),
(8,'Casquinha de Chocolate','Casquinha com sorvete de chocolate',6.00,1,7,''),
(8,'Açaí na Tigela','Açaí batido com granola e banana',15.00,1,7,''),
(8,'Sorvete de Flocos','Bola de sorvete de flocos',7.00,1,7,''),
(8,'Milk Shake de Morango','Milk shake cremoso de morango',13.00,1,7,''),
(9,'Espresso Duplo','Dose dupla de café espresso',7.50,1,1,''),
(9,'Café Gelado','Café espresso servido com gelo',9.00,1,1,''),
(9,'Chocolate Quente','Chocolate quente cremoso',8.50,1,1,''),
(9,'Torta de Maçã','Fatia de torta de maçã com canela',10.00,1,3,''),
(9,'Scone com Geleia','Scone amanteigado com geleia de frutas vermelhas',9.50,1,3,''),
(10,'Pão de Forma Integral','Pão de forma integral, unidade',8.00,1,2,''),
(10,'Baguete','Baguete francesa crocante',6.50,1,2,''),
(10,'Pão Doce','Pão doce recheado com creme',5.50,1,2,''),
(10,'Rosquinha de Coco','Rosquinha assada com coco ralado',4.00,1,2,''),
(10,'Pão de Alho','Pão de alho amanteigado, porção',12.00,1,2,''),
(11,'Trufa de Chocolate','Trufa artesanal de chocolate meio amargo',4.50,1,8,''),
(11,'Bombom Recheado','Bombom recheado com brigadeiro',3.50,1,8,''),
(11,'Brownie','Brownie de chocolate com nozes',8.00,1,3,''),
(11,'Beijinho','Beijinho de coco, unidade',2.80,1,3,''),
(11,'Torta de Ninho com Morango','Fatia de torta de leite ninho com morango',12.00,1,3,''),
(12,'Refrigerante Lata','Refrigerante gelado, lata 350ml',6.00,1,4,''),
(12,'Suco de Uva Integral','Suco de uva integral, 300ml',9.00,1,4,''),
(12,'Energético','Bebida energética, lata 250ml',10.00,1,4,''),
(12,'Água Mineral','Água mineral sem gás, 500ml',3.50,1,4,''),
(12,'Chá Gelado de Pêssego','Chá gelado sabor pêssego, 300ml',7.00,1,4,''),
(12,'Café Gelado Garrafa','Café gelado adoçado, garrafa 300ml',8.50,1,4,''),
(15,'Croissant Arriel (Parma)','Nosso primeiro croissant salgado! Croissant, presunto tipo parma, muçarela de búfala, molho pesto, rúcula e tomate grape.',32.00,1,5,'/uploads/produtos/0d5424b0-6d40-4a67-9d9c-68c3fba8b45a.webp'),
(15,'Quiche de Frango Cremoso','Massa amanteigada recheada com frango cremoso (requeijão). Nossas quiches são feitas com manteiga pura e creme de leite fresco.',24.00,1,5,'/uploads/produtos/6f5b4ee6-40cc-451c-a22a-263b5d8d3370.webp'),
(15,'Quiche de Tomate com Queijo e Alho Poró','Quiche feita com massa briseé, recheada com tomate confitado, alho poró e queijos (Parmesão, mussarela e mussarela de búfala).',24.00,1,5,'/uploads/produtos/f69b711e-82b7-4c69-a31d-a7a2bce10c88.webp'),
(15,'Croissant Brie & Geleia de Cebola Roxa','Croissant com queijo brie derretido, geleia de cebola roxa artesanal e lâminas de amêndoas. Equilíbrio perfeito entre o amanteigado, o doce e o salgado.',28.00,1,5,'/uploads/produtos/74b97393-8412-4f91-b558-835c43c9ab4f.webp'),
(15,'Quiche Lorraine','Um clássico da culinária francesa, originária da região da Lorena (Alsácia-Lorena). Feita com massa briseé recheada bacon e queijo Gruyère.',24.00,1,5,'/uploads/produtos/d01deffa-f9a8-41fa-9b20-dfdbec7c4807.webp'),
(15,'Croissant Tradicional','O produto mais famoso da Kantine. Feito com farinha francesa e pura manteiga.',13.00,1,2,'/uploads/produtos/7d0f04a7-e63d-4f64-ae0e-378f2633b7e2.webp'),
(15,'Croissant de Frango','Um dos favoritos. Recheio suculento de frango desfiado com queijo muçarela e requeijão.',29.00,1,5,'/uploads/produtos/e6372619-5ac7-4f54-8be0-5e942e3a0a23.webp'),
(15,'Croissant Ragoût de Carne Seca','Uma releitura "Brasil-França" com carne seca desfiada, molho cremoso de queijo, muçarela, toque de mostarda Dijon, picles agridoce, rúcula e tomate grape.',32.00,1,5,'/uploads/produtos/97698316-1160-46ee-acdf-4d490753ae55.webp'),
(15,'Croissant de Presunto e Queijo','Croissant recheado com presunto, queijo muçarela e requeijão.',27.00,1,5,'/uploads/produtos/0835a9b2-de00-439e-a772-cbb261d4bdb7.webp'),
(15,'Croissant de Brie com Mel','Croissant recheado com queijo brie derretido e finalizado com mel.',27.00,1,5,'/uploads/produtos/be9cf17a-ab39-40b2-b95b-09726d776e10.webp'),
(15,'Croissant de Brie com Pesto','Croissant recheado com queijo brie derretido e toque de molho pesto. *Imagem ilustrativa - o pesto vai apenas dentro do croissant*',27.00,1,5,'/uploads/produtos/a99849f5-0478-4e36-ba6e-474670d7940c.webp'),
(15,'Croque Monsieur','O clássico sanduíche francês. Nossa versão vai presunto, muçarela e molho mornay (com queijo Gruyère) no brioche artesanal tostado.',31.00,1,6,'/uploads/produtos/9cd1e1a7-46b4-442d-b27a-4005290f26b2.webp'),
(15,'Baconroll','Massa folheada recheada com bacon e mel.',18.00,1,5,''),
(15,'Croissant de Cogumelos','Croissant recheado com cogumelos no molho mornay (queijo Gruyère) e queijo muçarela. É uma ótima opção para os vegetarianos! Cogumelos utilizados: shimeji, shitake e paris.',29.00,1,5,'/uploads/produtos/d1ab7a63-c7ba-4f6e-8482-69b8e024b246.webp'),
(15,'Croissant Tostado com Requeijão','Croissant tostado com uma casquinha douradinha de queijo e requeijão por dentro.',29.00,1,5,'/uploads/produtos/35184581-f4d2-4019-95d0-41246fc0e488.webp'),
(15,'Bagel Milano','Bagel tostado, recheado com salaminho italiano, requeijão cremoso, picles agridoce, tomate grape e rúcula fresca, finalizado com um toque de mostarda Dijon. Uma combinação irresistível de sabores e texturas!',36.00,1,6,'/uploads/produtos/24f8c8c6-bd3a-4ad9-87e5-7d799ea108c8.webp'),
(15,'Croissant de Eggs & Bacon','Croissant recheado com ovos mexidos cremosos e bacon.',29.00,1,5,'/uploads/produtos/fc205bec-4f5a-40b7-b194-54b008793169.webp'),
(15,'NY Bagel Parma','Parma, muçarela, picles agridoce e mostarda — intenso e marcante.',35.00,1,6,'/uploads/produtos/dede5e09-7686-4c22-a36a-557122d2c12e.webp'),
(15,'LOX Bagel (Salmão)','Salmão curado, Requeijão, alcaparras, cebola roxa e tomate — clássico nova-iorquino.',38.00,1,6,'/uploads/produtos/7138f084-91c2-4a00-b269-0059baee1f41.webp'),
(15,'Croissant de Queijo Quente','Croissant recheado com queijo mussarela e um toque de requeijão.',27.00,1,5,''),

-- PÂTISSERIE FRANCESA & SOBREMESAS
(15,'Choux de Morango','Choux (massa tipo carolina) recheada com morangos frescos, creme de leite fresco batido e creme Kantine! Absurdamente maravilhosa!!',24.00,1,3,'/uploads/produtos/5eee0bd3-c14a-4698-aad8-4ee09f4423e1.webp'),
(15,'Bolo de Pote Prestígio','Bolo no pote de Coco e Chocolate',24.00,1,3,'/uploads/produtos/4add6241-3a25-4e75-8942-505314324db7.webp'),
(15,'Fatia Três Chocolates','Uma das maiores queridinhas dos Kantiners: base de brownie de chocolate e mousse de chocolate meio amargo, ao leite e branco. É incoerentemente leve e chocolatudo.',26.00,1,3,'/uploads/produtos/d619097d-7612-4f86-adf3-e6ddadcf5a67.webp'),
(15,'Pão de Mel','Massa perfumada com especiarias, recheada com uma fina camada de recheio e coberta com puro chocolate ao leite. Aproximadamente 30g.',8.00,1,3,'/uploads/produtos/d612fc67-eed7-4162-98b4-462f8d7ff4e2.webp'),
(15,'Croissant de Amêndoas','Croissant tradicional passado em uma calda, recheado com uma pasta de amêndoas e assado novamente. Ao assar a pasta fica durinha e o croissant docinho e bem amanteigado. Uma "gourmandise", como dizem os franceses.',18.00,1,3,'/uploads/produtos/1c50ace3-69f1-4aa7-b40d-20f8a5d20040.webp'),
(15,'Entremet Marta Rocha (Bolo)','Uma das nossas campeãs de venda: bolo de chocolate, creme Kantine com crocante de castanha de caju, disco de suspiro, pão de ló, geleia de damasco, creme de leite fresco batido e uma casquinha fina de chocolate branco com castanhas caramelizadas.',26.00,1,3,'/uploads/produtos/72804da4-ea63-4eec-9655-2ff3e8f6ba39.webp'),
(15,'Entremet Citron (limão)','Entremet com formato de limão siciliano. Composto de mousse levinha de limão, insert (recheio) de gel cremoso de limão e cobertura de chocolate branco. É bemmmm azedinho e tem pouco açúcar. Pra quem gosta de sobremesas diferentes, ácidas e com muito contraste. Manter refrigerado.',27.00,1,3,'/uploads/produtos/a7d00437-8828-437f-826a-bd8f606d6b98.webp'),
(15,'Entremet Leo Ávila (Bolo)','Pão de ló com recheio cremoso de abacaxi e chocolate branco. Manter refrigerado.',26.00,1,3,'/uploads/produtos/8741eb3d-e78a-4106-bbba-fbe0bf1cf91a.webp'),
(15,'Entremet Leo Ávila 2.0 (Bolo)','Pão de ló com recheio cremoso de abacaxi e leite ninho. Manter refrigerado.',26.00,1,3,'/uploads/produtos/c6d0fc07-985b-4b2f-ac44-808b470c3756.webp'),
(15,'Croissant de Nutella com Morango','Croissant recheado com Nutella pura e pedaços de morangos frescos.',29.00,1,3,'/uploads/produtos/8a1c6a6c-9117-46e6-971c-4de870c05094.webp'),
(15,'Croissant Kantine','Nosso delicioso croissant recheado com creme Kantine, morangos frescos e chantilly.',30.00,1,3,''),
(15,'Croirangô','Essa sobremesa nasceu 100% de uma brincadeira na cozinha e se tornou um dos produtos mais vendidos na casa. Adaptamos o bombom de morango para o croissant. Segue o desaforo: croissant com creme Kantine e morangos frescos cobertos com ganache de chocolate.',32.00,1,3,'/uploads/produtos/8ec24047-f41c-4793-8dc3-c8467468687f.webp'),
(15,'Fatia de Chocotone Recheada','Fatia do nosso Kantitone tradicional coberta com nossos recheios. (150G)',28.00,1,3,'/uploads/produtos/ad8cdfc3-206d-427e-9d4a-1504f6dc8593.webp'),
(15,'Choux de Pistache com Nutella','Choux (massa tipo carolina) recheada com Nutella e Pistache',28.00,1,3,'/uploads/produtos/4434552a-f455-43e1-a518-c0abc4df1bc1.webp'),
(15,'Croissant com Pistache','Croissant com recheio da choux de pistache, muuuitooo boooooa!!',30.00,1,3,'/uploads/produtos/4227d297-b376-4030-bd25-6286d514a833.webp'),
(15,'Bolo de Pote Chocolatudo','Bolo de chocolate entremeado por um recheio cremoso e aveludado de chocolate. Ideal pra quem gosta das coisas mais docinhas.',20.00,1,3,'/uploads/produtos/444768b1-7702-40a5-aa56-d5509bfb7b0e.webp'),
(15,'Croissant de Pistache e Morango','Nosso croissant tradicional recheado com creme de pistache e pedaços de morango.',30.00,1,3,''),
(15,'Entremet Chocolatudo (Bolo)','Bolo de chocolate entremeado por um recheio de mousse de chocolate ao leite. Ideal pra quem gosta de mais docinho e mais intensidade! Manter refrigerado.',27.00,1,3,'/uploads/produtos/45529775-eba1-4aab-b51f-d57ad078152e.webp'),
(15,'Choux de Pistache','Choux (massa tipo carolina) recheada com nosso famoso creme de pistache.',25.00,1,3,'/uploads/produtos/875e8be6-b415-4cdb-a9fa-c3bf0c318a92.webp'),

-- LEVE, FUNCIONAL E PROTEICO
(15,'Bolo Integral de Banana (Sem açucar, sem Trigo, sem Leite)','Fatia de bolo de banana feito com mix de farinhas sem trigo, sementes de gergelim e uva passa branca. Não vai açúcar refinado nem trigo e leite.',12.00,1,3,'/uploads/produtos/263f12c9-11e5-45e9-9c37-822fc7680c35.webp'),
(15,'Brownie (LOW CARB, SEM AÇÚCAR E SEM TRIGO)','Brownie sem açúcar e sem trigo Ingredientes: chocolate sem açúcar , ovos, manteiga, xilitol e farinha de amêndoas. Produto low carb, sem açúcar, sem trigo. Contém lactose. Atenção: esse produto pode ter traços de glúten, não sendo indicados para celíacos.',17.00,1,3,'/uploads/produtos/1e401d32-cf89-4d43-844b-20df89746596.webp'),
(15,'Pote de Brownie com Morangos (LOW CARB, SEM AÇÚCAR e SEM TRIGO)','Creme de leite batido em chantilly, brownie e morangos frescos. Este produto não contém açúcar nem trigo. Produto low carb.',26.00,1,3,'/uploads/produtos/6be0ddfd-293a-47ea-9fd8-c7d5e65ecd7a.webp'),
(15,'Mousse Francesa de Chocolate ZERO','A receita preferida da Chef (mas na versão sem açúcar). Feita com chocolate Amargo (53,0% Cacau). É para quem gosta de chocolate intenso. Amantes alucinados de chocolate ao leite, fujam! kkkk',32.00,1,3,'/uploads/produtos/b5480b0b-cae9-41c3-bff0-3eecbb9ea627.webp'),
(15,'Frapê de Whey Zero','Pra galera Fit: ouvimos vocês! Fizemos uma bebida com 1 scoop de Whey, leite zero lactose, gelo e um shot de espresso. Cerca de 17g de proteína e 180 calorias.',29.00,1,4,'/uploads/produtos/8e39271b-4177-4c15-aa83-a43162c16ddf.webp'),

-- LE PETITS (Miniaturas)
(15,'Mini Baconroll','Massa folheada recheada com bacon e mel.',5.00,1,5,''),
(15,'Combo Mini Baconroll','Massa folheada recheada com bacon e mel. 4 unidades.',15.00,1,5,''),
(15,'Mini Croissant Tradicional','Versão miniatura do nosso croissant tradicional.',9.00,1,2,'/uploads/produtos/ee13f207-16f1-490e-89d8-c053521b5adb.webp'),
(15,'Mini Croissant Recheado (salgados)','Versão miniatura do nosso croissant de frango, presunto e queijo, arriel e tostado.',15.00,1,5,'/uploads/produtos/3af97f8e-7385-4a25-aa97-8337709a3b81.webp'),
(15,'Mini Croissant recheado (doces)','Versão miniatura do nosso croissant de nutella e morango, só nutella, creme kantine e croirângo.',15.00,1,3,'/uploads/produtos/c123b5c5-f405-42c9-853e-cde6c6d0926c.webp'),
(15,'Mini Croissant de Amêndoas','Versão em miniatura do croissant de amêndoas.',12.00,1,3,''),

-- CHOCOLATES E MACARONS
(15,'Brookie','Nosso primeiro carro chefe: é um brownie bem chocolatudo com pedaços de chocolate no formato de cookie! Sugerimos levá-lo ao microondas por alguns segundos antes de consumir.',16.00,1,3,'/uploads/produtos/2dbda3b3-17d1-4f3a-a13e-d097f2c0724b.webp'),
(15,'Bombom Meio Amargo com Nutella e Castanha de Caju','Bombom com chocolate meio amargo com nutella e castanhas de caju',12.00,1,8,'/uploads/produtos/643d58be-a5d2-4846-9709-e465ec362bd7.webp'),
(15,'Bombom Zero','Bombom Maciço de Chocolate meio amargo zero com amêndoas',6.00,1,8,''),
(15,'Mini Pão de Mel','Massa macia e aromática feita com mel e especiarias, recheada com delicioso doce de leite e coberta com uma generosa camada de (Chocolate Alpino)',12.00,1,3,''),
(15,'Waffer de Nutella','Pensa num biscoito crocante recheado com bastante Nutella pura e coberto por chocolate ao leite... Agora clica aí e pede porque esse trem é bom demaisssss.',18.00,1,8,'/uploads/produtos/4d886109-acda-42ad-86e3-8dc72739701c.webp'),
(15,'Bombom de Frutas Vermelhas','Bombom de frutas vermelhas.',6.00,1,8,'/uploads/produtos/0a8efbd3-4529-47de-9256-3a5fef9dedba.webp'),
(15,'Bombom Pralinê','Bombom pralinê.',6.00,1,8,'/uploads/produtos/6a030bfd-722b-4f36-9c7d-02d08cc69acf.webp'),
(15,'Waffer de Kinder','Pensa num biscoito crocante recheado com bastante creme de kinder coberto por chocolate branco... Agora clica aí e pede porque esse trem é bom demaisssss.',18.00,1,8,''),
(15,'Bombom de Caramelo Salgado','Bombom de chocolate meio amargo com recheio de caramelo salgado.',6.00,1,8,'/uploads/produtos/a3633494-c361-407c-b4d3-bd25aca83cfb.webp'),
(15,'Bombom de Chocolate (Blend de chocolate ao leite e meio amargo)','Bombom Maciço de Chocolate (blend de chocolate ao leite e meio amargo) amêndoas, castanha de caju, damasco e cranberry.',6.00,1,8,''),
(15,'Bombom de Pistache','Bombom de pistache.',6.00,1,8,'/uploads/produtos/a0a5ad72-e927-4f7c-97cb-e84db8013229.webp'),

-- BOULANGERIE & EMPÓRIO (LEVE PARA CASA)
(15,'Torta Três Chocolates 1kg','Uma das maiores queridinhas dos Kantiners: base de brownie de chocolate e mousse de chocolate meio amargo, ao leite e branco. É incoerentemente leve e chocolatudo.',180.00,1,3,'/uploads/produtos/c3918bff-8a01-45c9-a9e4-c0647b7249dd.webp'),
(15,'Croissant Tradicional Congelado','Croissant tradicional congelado para assar em casa.',10.00,1,2,'/uploads/produtos/9d79467e-a3c3-437a-a279-5266a44f7d7b.webp'),
(15,'Cappucino Zero 70g','Cappuccino zero açúcar, pacote de 70g.',32.00,1,1,'/uploads/produtos/c55dee60-ca0f-4f6a-8cc3-a36c97a8b237.webp'),
(15,'Cappucino Tradicional 100g','Cappuccino tradicional, pacote de 100g.',28.00,1,1,'/uploads/produtos/cd7bb85b-bafb-4887-8fbe-279dd0522e0d.webp'),
(15,'Chocolate Quente 70g','Chocolate quente, pacote de 70g.',32.00,1,1,'/uploads/produtos/17330cde-266f-4333-a688-6d37f7f8760b.webp'),
(15,'Café Especial Kantine - Chocolate Caramelo','Café especial com notas de Chocolate Caramelo Descrição para os apreciadores de café especial: fundo de caramelo, mel, laranja e açúcar mascavo, com doçura envolvente. Acidez tartárica leve, proporcionando uma sensação equilibrada e suave. Corpo cremoso, com finalização longa e persistente. Pontuação: 84 pontos. Contém 250g.',49.00,1,1,'/uploads/produtos/c5bac4c7-b14d-4b45-b4a8-0ee11aff2950.webp'),
(15,'Café Especial Caminho Verde','Café 100% Arábica – Região do Cerrado Mineiro Delicie-se com este café torrado cuidadosamente, que apresenta notas sensoriais de chocolate, leve toque de doce de leite, caramelo e nozes. Uma experiência rica e equilibrada, perfeita para quem aprecia os sabores autênticos do Cerrado Mineiro. Contém 250g.',45.00,1,1,'/uploads/produtos/4a3a42f1-38b0-49cf-a032-f54720a9264a.webp'),
(15,'Sorvete de Doce de Leite no Pote','Sorvete artesanal de doce de leite argentino 150ml',24.00,1,7,'/uploads/produtos/4fffbe45-9e5f-4266-b47f-3540895b2508.webp'),
(15,'Merengue de Pistache no Pote','Creme de pistache (o mesmo da choux de pistache), morangos frescos, suspiro com toque de limão e pistache triturado. Essa é uma sobremesa surpreendente e fresca, ideal para os amantes de pistache com morango.',26.00,1,3,'/uploads/produtos/4a773018-7f34-4282-b996-1de1e68fca21.webp'),
(15,'Merengue de Morango no Pote','Sobremesa bem levinha feita com morangos frescos picados, creme Kantine levinho, creme de leite fresco batido e suspiros feitos na nossa cozinha. Vem menos quantidade do que na taça. 200ml',25.00,1,3,'/uploads/produtos/ca819051-1185-4795-96bb-6cc3ee3b16f8.webp'),
(15,'Brioche Artesanal','Brioche da casa feito com ovos e manteiga. Rende aproximadamente 18 fatias (660g). Sugestão de consumo: levar no forno, na torradeira elétrica ou na frigideira e comer com manteiga, geleia ou embutidos. Pode ser usada para fazer misto quente e french toast.',45.00,1,2,'/uploads/produtos/1f5a78fe-00bd-4714-b6d9-7a24f42dc9d6.webp'),
(15,'Potinho de Suspiros','Leve, docinho e que derrete na boca! Contém aprox. 40g',17.00,1,3,'/uploads/produtos/7b2a3d7d-268e-4d51-8b7c-6f21e065dc5f.webp'),
(15,'Sablés de Natal','Pote com 150g de sablé',28.00,1,3,'/uploads/produtos/db1cc078-88cd-40e7-9297-f18c0fa573b6.webp'),
(15,'Pipoca Gourmet','Pipoca de chocolate branco com leite ninho 110g',24.00,1,3,'/uploads/produtos/7a8576d5-15fb-4b26-ba03-50dd3532d49f.webp'),

-- BEBIDAS REFRESCANTES & SHAKES
(15,'Suco de Laranja','Suco natural de laranja. Contém 300ml. (Não vai adoçado) Nosso suco de laranja é 100% natural! Por ser produzido exclusivamente com frutas frescas, seu sabor, cor e doçura podem variar naturalmente de acordo com a safra e a época do ano.',14.00,1,4,'/uploads/produtos/d577b908-c208-40c8-ae8c-67153ee0ea47.webp'),
(15,'Suco de Laranja com Morango','Suco natural de laranja com morango. Contém 300ml. (Não vai adoçado)',14.00,1,4,'/uploads/produtos/31e8ef5c-a0c1-458d-83ae-5b991b81a56b.webp'),
(15,'Suco de Morango','Suco natural de morango. Contém 300ml. (Não vai adoçado)',14.00,1,4,'/uploads/produtos/c093ad34-0559-442c-b943-f604bc2ce8f9.webp'),
(15,'Frapê de Morango','Frapê de morango feito com morangos frescos e doce na medida certa. Nossos frapês são bebidas geladas feitas à base de leite e bastante gelo.',28.00,1,4,'/uploads/produtos/5f975b27-7a74-48fd-babe-263d2217f927.webp'),
(15,'Frapê de Nutella','Frapê de Nutella (Nutella de verdade!). Decorado com Nutella pura. Nossos frapês são bebidas geladas feitas à base de leite e bastante gelo.',29.00,1,4,'/uploads/produtos/164c299c-4f57-4a2b-91d0-cf6933dd3964.webp'),
(15,'Água Mineral Com Gás','Água mineral com gás.',5.50,1,4,'/uploads/produtos/a68d6d19-6494-4626-96af-b98cde9f1229.webp'),
(15,'Água Mineral Sem Gás','Água mineral sem gás.',5.00,1,4,'/uploads/produtos/25570bd6-2aec-4013-87c1-c4a8f5a30ce6.webp'),
(15,'Refrigerantes','Escolha seu refri',8.00,1,4,'/uploads/produtos/c6f05447-ed5f-4f95-882c-d99792ed5764.webp'),

-- ADICIONAIS
(15,'Ganache','Adicional de ganache de chocolate ao leite (contém 46g)',8.00,1,NULL,''),
(15,'Geleia de Frutas Vermelhas','Adicional de geleia de frutas vermelhas (contém aproximadamente 43g)',6.00,1,NULL,'/uploads/produtos/e9370f33-89b7-46d5-8bb2-e8bc88d01a0c.webp'),
(15,'Nutella','Adicional de Nutella (contém 53g)',7.00,1,NULL,'/uploads/produtos/5b7e4097-99ed-4713-87b9-6e06119920f5.webp'),
(15,'Doce de leite','Adicional de doce de leite (contém 42g)',6.00,1,NULL,'/uploads/produtos/48c2fa64-de9d-4950-9db5-36b84d12c89a.webp'),
(15,'Creme de Pistache','Adicional de creme de pistache (contém 40g)',8.00,1,NULL,'/uploads/produtos/35aee0b7-7c9c-41c0-9a35-9adf400a4aed.webp'),
(15,'Manteiga','Adicional de manteiga (contém 20g)',4.00,1,NULL,'/uploads/produtos/f6a1d418-f373-49d5-a897-11efb92d146e.webp'),
(15,'Morango','Adicional de morango (contém aproximadamente 60g)',6.00,1,NULL,'/uploads/produtos/3530a407-2ffb-4a91-8f2c-71f0e4a84b03.webp'),
(15,'Mel','Adicional de mel (contém 25g)',5.00,1,NULL,'/uploads/produtos/3530a407-2ffb-4a91-8f2c-71f0e4a84b03.webp'),
(15,'Pesto','Adicional de tomate pesto (contém 10g)',5.00,1,NULL,''),

-- EMBALAGENS
(15,'Sacola Rosa para Presente','Sacola rosa para presente.',5.00,1,NULL,''),
(15,'Caixa para Presentear G','Caixa para presentear tamanho G.',12.00,1,NULL,''),
(15,'Caixa para Presentear P','Caixa para presentear tamanho P.',7.00,1,NULL,'/uploads/produtos/883e3141-8109-43ab-a91c-4ecfb85cad81.webp'),
(15,'Sacola Vermelha de Natal com Visor','Sacola vermelha de Natal com visor.',8.00,1,NULL,'/uploads/produtos/5e828623-f564-45e9-8870-7cfe0e5b25b2.webp'),
(15,'Sacola de Natal Cesto','Sacola de Natal em formato de cesto.',8.00,1,NULL,'/uploads/produtos/07e1683d-a91d-484d-84f8-9d658f27f43f.webp'),
(15,'Sacola Térmica para Delivery','Sacola térmica para delivery.',5.00,1,NULL,'/uploads/produtos/aa299b59-ce45-4daa-a94b-442f3cdbfb4e.webp'),

-- PARA PRESENTEAR
(15,'Cesta Experiência Kantine: Brunch Kantine','O melhor café para presentear quem você ama! Vai numa caixa Kantine com: 1 croissant da casa, 2 mini baconroll, 1 roulé à la Parisienne (brioche enrolado com presunto, cebola caramelizada e queijo gruyère), 1 waffle de pão de queijo, 1 mini baguete de longa fermentação, 1 mini geleia artesanal de frutas vermelhas, 1 mini manteiga defumada artesanal, sablé de amêndoas , 1 madeleine de limão e mel, 1 pote de iogurte grego artesanal com calda de frutas amarelas sem açúcar 1 mini granola artesanal de croissant, 1 dripcofee, 1 sachê de cappuccino Kantine, 1 suco natural de laranja, morangos frescos, 1 entremet da vitrine 1 cartãozinho com envelope.',198.00,1,NULL,'/uploads/produtos/e7e3f5a8-2e18-45ad-a4d1-88babec66849.webp'),
(15,'Cesta Bonjour','O melhor café para presentear quem você ama! A caixa Bonjour Maman é composta por 1 croissant tradicional, 1 roulé à la Parisienne (brioche enrolado com presunto, cebola caramelizada e queijo gruyère), 1 mini baconroll, 1 mini geleia artesanal de frutas vermelhas, 1 madeleine de limão e mel, 1 sablé de amêndoas , 1 suco natural de laranja, 1 drip coffee, morangos frescos e 1 cartãozinho com envelope.',108.00,1,NULL,'/uploads/produtos/af6cdad0-20c1-4519-8966-30b8aded8a08.webp'),
(15,'Cesta Le Petit','Quer enviar um mimo? Essa é uma ótima opção! Uma "lancheira" com 1 croissant tradicional, 1 mini geleia artesanal de frutas vermelhas, 1 madeleire de limão e mel, 1 drip coffee e 1 cartão com envelope.',58.00,1,NULL,'/uploads/produtos/abf215a0-201a-4077-a02a-28437e4e9e13.webp'),
(15,'Caixa Para Presentear - Clássica','Uma caixa cheia de delícias.. Contém: 2 Croissants Tradicionais 1 Geleia de Frutas Vermelhas 1 Manteiga 1 Adicional de Morango 1 Suco Natural (Laranja ou Morango) 1 Bebida de sua escolha (Cappuccino Gelado ou Chocolate Quente) 1 Entremet de Frutas Vermelhas',98.00,1,NULL,'/uploads/produtos/37ddf809-6a68-4486-84d5-ef99f5b46ff1.webp'),
(15,'Caixa para Presentear - Experiência','Uma caixa mais recheada de nossas delícias! Contém: 1 Croissant Tradicional 1 Croissant Recheado (Presunto e Queijo ou Queijo Quente) 1 Entremet da vitrine 1 Suco Natural (Laranja ou Morango) 1 Bebida da sua escolha (Cappuccinon Gelado ou Chocolate Quente) 1 Cookie Brownie 1 Manteiga 1 Geleia de Frutas Vermelhas 1 Adicional de Morango',126.00,1,NULL,'/uploads/produtos/44324406-eb2c-4826-aad3-9df920418a73.webp'),
(15,'Escrever Recado','Por favor, escreva na descrição a sua mensagem.',0.00,1,NULL,''),
(15,'Meias Kantine','Meias Kantine.',39.00,1,NULL,''),
(15,'Pelúcias','Pelúcias Kantine.',49.00,1,NULL,''),
(15,'Pote de Sablé e Café Especial','Pote com 150g de sablé Pacote com 250g de café especial',72.00,1,NULL,''),
-- VEREDAS DO CERRADO (EDIÇÃO ESPECIAL)
(14,'Capricho da Roça','Pão de Lurdes na chapa com manteiga de leite, queijo minas meia cura, cupim desfiado, geleia de cebola e vinho. Cebolinha para finalizar',25.00,1,6,'/uploads/produtos/7aaf0e46-b80e-40f7-a401-c343a284b25d.jpg'),
(14,'Roceiro do Cerrado','Pão de Lurdes na chapa com manteiga, queijo minas meia cura maçaricado, finalizado com mel.',19.00,1,6,'/uploads/produtos/d921e56c-352a-4082-a775-9b772d439269.jpg'),
(14,'Roceiro de Minas','Pão de Lurdes na chapa com manteiga. Acompanhamentos opcionais',9.00,1,2,'/uploads/produtos/820563c4-04a2-4728-a78f-7d22d22d1470.jpg'),
(14,'Xique Xique de Minas','Pão de Lurdes, doce de leite pastoso, queijo Minas meia cura e banana. Maçaricado e polvilhado com açúcar e canela.',22.00,1,6,'/uploads/produtos/1becefd0-cb61-47a6-9fe9-5026fd49ed54.jpg'),
-- BEBIDAS QUENTES
(14,'Café Miau (Coado)','Café especial 100% arábica, com notas de chocolate e doce de leite com tons de nozes. Coado no V60, possui acidez cítrica, corpo médio e finalização média.',9.00,1,1,'/uploads/produtos/9f1236b4-2a49-45ff-9c4f-0990a803f218.jpg'),
(14,'Pingato','Café especial coado com adicional de leite vaporizado.',12.00,1,1,'/uploads/produtos/f7ec8426dd1cdf0ba11ee33f90615c83.jpg'),
(14,'Catpuccino Gatô','Cremoso, doce e de textura impecável, com um sabor único e reconfortante. Popularmente conhecido como Cappuccino Brasileiro.',16.00,1,1,'/uploads/produtos/40fa0d9b-3beb-4087-bd91-86d583898d90.jpg'),
(14,'Catpuccino Italiano','Espresso com leite vaporizado, para quem gosta de suavidade no café sem perder o sabor.',16.00,1,1,'/uploads/produtos/504dd186-f1a0-451f-96b9-8ad7c4c99ed8.jpg'),
(14,'Afogato','Uma dose de café espresso com sorvete e calda de chocolate.',18.00,1,1,'/uploads/produtos/f4f7bdf7-bc1d-4b63-b28b-5a93e3b432ea.jpg'),
(14,'Espresso Curto','Uma dose de café 100% arábica, torrado e moído na hora, com sabor intenso, corpo médio e notas de avelã.',9.90,1,1,'/uploads/produtos/08a3e99c-239b-4e5d-a7e9-edbf2a2752bc.jpg'),
(14,'Espresso Duplo','Duas doses de café 100% arábica, torrado e moído na hora, com sabor intenso, corpo médio e notas de avelã.',15.90,1,1,'/uploads/produtos/f9afb636-33cd-4189-a8f4-dda432249038.jpg'),
(14,'Espresso Longo','Uma dose mais suave de café 100% arábica, torrado e moído na hora, com mais água.',9.90,1,1,'/uploads/produtos/f9afb636-33cd-4189-a8f4-dda432249038.jpg'),
(14,'Chocolate Quente','Bebida cremosa à base de cacau estilo europeu, perfeita para saborear com calma e prazer.',16.00,1,1,'/uploads/produtos/aa302a35-6f12-475d-84dd-8520b9538620.jpg'),
(14,'Moccaccino','Uma dose de café espresso com leite vaporizado e calda de chocolate. Perfeito para quem adora a combinação de chocolate com café.',19.00,1,1,'/uploads/produtos/6ac3eb0e-4fc6-4305-a28a-1639e83314b9.jpg'),
(14,'Macchiato Caramelo','Uma dose de café espresso com leite vaporizado, xarope de caramelo salgado e calda de caramelo.',20.00,1,1,'/uploads/produtos/60610ef8-bdbb-4043-9f08-552dcd37fefc.jpg'),
(14,'Chá Twinings','Produzidos com ingredientes orgânicos, são livres de corantes ou aromatizantes artificiais. Além disso, não possuem glúten e adição de açúcar.',11.00,1,4,'/uploads/produtos/5351c20d-079e-477a-95b1-cd3ad477fd37.jpg'),
-- BEBIDAS GELADAS
(14,'Soda Italiana','Gelo, xarope e água com gás, uma bebida leve e vibrante.',12.00,1,4,'/uploads/produtos/1c876ba9-aece-4422-b7ba-428d2f60b245.jpg'),
(14,'Iced Latte Strawberry','Leite cremoso com baunilha, xarope Vora® de morango e uma dose de espresso.',23.00,1,1,'/uploads/produtos/60d5f5c6-e554-460f-b6c3-0e3c51c5f6af.jpg'),
(14,'Iced Latte','Leite cremoso, xarope Vora®, uma dose de espresso e calda de caramelo.',19.00,1,1,'/uploads/produtos/e8f81031-ba85-424b-80e8-998461b5417f.jpg'),
(14,'Café Dalgona','Bebida cremosa de leite, café solúvel, açúcar e xarope de caramelo salgado.',19.00,1,1,'/uploads/produtos/59a93259-42e8-4319-83ee-6119d0b3b1b0.jpg'),
(14,'Catpuccino Gatô Gelado','Cremoso, de textura impecável, com um sabor único e reconfortante.',18.00,1,1,'/uploads/produtos/5a606319-ed82-4e3c-a692-7aae3fb41cee.jpg'),
(14,'Frapuccino','Combinação de cappuccino, leite e gelo triturado. Bebida cremosa parecida com milk-shake.',22.00,1,1,'/uploads/produtos/d42a5f31-283c-4be2-b1fa-334c3904204b.jpg'),
(14,'Frappé de Morango','Base de baunilha, xarope de morango, leite e gelo triturado.',22.00,1,4,'/uploads/produtos/e0521024-bcb1-4c26-be4d-d5b52f321c5f.jpg'),
(14,'Espresso Tônica','Espresso curto, água tônica, rodelas de limão e gelo. Uma combinação refrescante e leve, perfeita para quem busca um sabor único.',16.00,1,1,'/uploads/produtos/ae476c13-5a9c-4c2f-8de5-88965459d440.jpg'),
(14,'Água sem Gás','Água mineral sem gás',5.00,1,4,''),
(14,'Água com Gás','Água mineral com gás',5.00,1,4,''),
(14,'Refrigerantes','Refrigerante gelado',8.00,1,4,'/uploads/produtos/fc27b7c9-8cba-4d63-8019-ebc674d645ed.jpg'),
(14,'Sucos Prats 300ml','Suco Prats, 300ml',12.00,1,4,'/uploads/produtos/51019ca9-4f0c-450f-b74d-250ffe2cff6d.jpg'),
-- TÔ DE DIETA!
(14,'Catpuccino Zero Açúcar (~145kcal)','Catpuccino sem adição de açúcar',18.00,1,1,'/uploads/produtos/e3a969e0-a3af-4243-b939-93e9021fd9f6.jpg'),
(14,'Catpuccino Proteico Gelado (~250 Kcal)','25g de whey protein, 20g de cappuccino zero açúcar, leite integral e gelo, adoçado com sucralose.',27.00,1,1,'/uploads/produtos/e27e1c55-affa-4adf-8f1d-74817ae2d89a.jpg'),
(14,'Toast de Ovos (~350kcal)','2 fatias de pão de forma tostados com 2 ovos mexidos.',18.00,1,6,'/uploads/produtos/aa2fd1b0-1c0f-4079-9ec6-cc31134e27cd.jpg'),
(14,'Ovos Mexidos (~225kcal)','2 ovos jumbo mexidos com cebolinha e 1 fio de azeite.',12.00,1,5,'/uploads/produtos/dcadca71-fc60-4c0e-aaae-f07bfe5a79d9.jpg'),
-- CROISSANTS
(14,'Croissant Mini','Dois mini croissants folhados.',17.00,1,2,'/uploads/produtos/acba0d38-3bc4-42f9-bd94-308af6ed548a.jpg'),
(14,'Croissant Tradicional','Um clássico croissant grande folhado e crocante.',22.00,1,2,'/uploads/produtos/3e1ed8c2-f3b0-4fd3-a3e6-5f62ef6d2f09.jpg'),
(14,'Croissant de Frango Desfiado','Croissant recheado com frango desfiado, requeijão e cheiro verde. Simplesmente delicioso.',35.50,1,5,'/uploads/produtos/1f328c7d-785b-41a9-8922-834a12adc03f.jpg'),
(14,'Croissant Cupim Desfiado','Croissant recheado com queijo canastra, cupim desfiado e molho pesto. Sabor irresistível.',39.50,1,5,'/uploads/produtos/02a45aac-ba21-4119-868f-1f0e2ad6cba0.jpg'),
(14,'Croissant de Tomate Confit','Croissant recheado com tomate confitado e muçarela, finalizado com molho pesto artesanal. Leve e saboroso.',35.50,1,5,'/uploads/produtos/5b46f9ef-c9a1-4545-b4e0-f8ef4e998553.jpg'),
(14,'Croissant de Parma','Croissant recheado com presunto Parma, tomate confit, cream cheese e molho pesto.',48.00,1,5,'/uploads/produtos/b47d9876-b304-4140-9170-e19d43fdd6ef.jpg'),
(14,'Pain au chocolat','Tradicional da culinária da França, do tipo viennoiserie. Consiste de massa folhada enrolada à volta de dois palitos de chocolate belga. Acompanha calda de chocolate.',30.00,1,3,'/uploads/produtos/9c4a9bc0-2917-4a79-a8f7-b4c229875a81.jpg'),
(14,'Trio de Mini Croissant Doce (Brigadeiro, Pistache e Morango com Nutella)','Trio de mini croissants doces nos sabores brigadeiro, pistache e morango com Nutella.',39.50,1,3,'/uploads/produtos/f343f842-30e9-4de8-856a-01492eb933ff.jpg'),
(14,'Croissant de Merengue','Croissant recheado com creme belga, morangos frescos, suspiros e açúcar de confeiteiro.',37.50,1,3,'/uploads/produtos/a24df419-49be-484d-823e-0dc92acbb281.jpg'),
(14,'Croissant de Morango e Nutella','Croissant recheado com Nutella e morangos frescos.',37.50,1,3,'/uploads/produtos/7e23c0e8-4756-4b7a-b440-5d51137e7476.jpg'),
-- MAIS COMIDINHAS
(14,'Croque Monsieur','Pão de forma, presunto, queijo muçarela, molho bechamel. Sabor leve e sofisticado.',22.00,1,6,'/uploads/produtos/82d19d12-eefe-4c94-a1e0-0c13deffe188.jpg'),
(14,'Croque Madame','Pão de forma, presunto, queijo muçarela, molho bechamel e ovo com gema mole. Completo e delicioso.',25.00,1,6,'/uploads/produtos/a6423885-3f37-4a0a-bfb4-89b93ae842f5.jpg'),
(14,'Croque Mademoiselle','Pão de forma, frango desfiado, queijo muçarela, finalizado com molho bechamel e queijo canastra gratinado.',28.00,1,6,'/uploads/produtos/7e0fbd61-0ab6-4879-8c41-996cd93795a7.jpg'),
(14,'Misto Quente','Pão de forma, queijo, presunto e manteiga. Simples e irresistível.',12.00,1,6,'/uploads/produtos/0ccbeae1-d451-4e89-803e-b22b5a1728cf.jpg'),
(14,'Queijo Quente','Pão de forma, queijo e manteiga. O clássico que nunca sai de moda.',10.00,1,6,'/uploads/produtos/30d121ae-bcc6-4244-a580-9f008567d78e.jpg'),
(14,'Banana Chicken','Pão de forma tostado na chapa, frango desfiado, muçarela, requeijão e banana.',23.00,1,6,'/uploads/produtos/c7e4e755-5fe0-4214-acf1-b96e2b0f605c.jpg'),
(14,'Toast de Ovos e Bacon','2 pães de forma, ovos mexidos, farofa de bacon e catupiry, finalizado com cheiro verde. Crocante e saboroso.',23.00,1,6,'/uploads/produtos/54f81f71-9d22-4612-a263-25149481d809.jpg'),
(14,'Toast de Tomate Confit','2 pães de forma, tomate confitado e queijo, acompanhado de molho pesto artesanal. Fresquinho e leve.',25.00,1,6,'/uploads/produtos/414d1818-b7ae-4a0f-a68d-5a5c64ef2044.jpg'),
(14,'Ovos Mexidos','2 ovos super cremosos com molho bechamel.',12.00,1,5,'/uploads/produtos/2e51d163-2a3b-4c07-9c2a-7f0adf0bbf42.jpg'),
(14,'Combo Gatô','2 croissants recheados com presunto e mussarela ou frango, 4 pães de queijo, molho pesto, requeijão, morangos frescos e ganache de chocolate, duas bebidas, podendo escolher entre café coado especial ou soda italiana.',95.00,1,5,'/uploads/produtos/0a2c8025-74e3-40a1-8d6e-0db4a62b30be.jpg'),
-- PARA ADOÇAR A VIDA
(14,'Bombom de Patinha','Deliciosas trufas de chocolate nobre super recheadas.',9.50,1,8,'/uploads/produtos/d46eba11-d415-4638-96cd-023a189caeba.jpg'),
(14,'Madeleines de Café e Cacau (Edição Limitada)','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados, irresistível versão com café e cacau.',19.90,1,3,'/uploads/produtos/1f1aefd4-4826-404e-86d4-a9fa9df20f66.jpg'),
(14,'Madeleines Tradicional','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados. Um clássico francês irresistível.',15.00,1,3,'/uploads/produtos/3bc9ddeb-5c3b-4fc2-a476-965191db3832.jpg'),
(14,'Cheesecake de Goiabada','Cheesecake super cremosa com goiabada, numa base crocante. Uma sobremesa doce e deliciosa, perfeita para quem ama sabores tradicionais.',17.00,1,3,'/uploads/produtos/6ef349f3-394e-4411-b619-43cb8b369c9a.jpg'),
(14,'Cheesecake de Frutas Vermelhas','Cheesecake cremosa com frutas vermelhas, numa base crocante.',17.00,1,3,'/uploads/produtos/546afbf6-09e1-487a-830a-674220f28d1b.jpg'),
(14,'Surpresa de Morango','Bombom aberto de morango com creme branco e ganache de chocolate meio amargo.',22.00,1,3,'/uploads/produtos/322bcaa1-66bc-410f-9d71-34187d143acf.jpg'),
(14,'Merengue','Camadas de creme belga, creme de nata com suspiros e morangos frescos, uma sobremesa delicada, doce e surpreendente.',22.00,1,3,'/uploads/produtos/cc47ffec-7a8f-4f8c-ac76-94cc6b154896.jpg'),
(14,'Açaí','Açaí puro na taça com aprox. 150g. Escolha os acompanhamentos de sua preferência.',12.00,1,7,'/uploads/produtos/e1ae5014-155e-4410-812a-e1c20e5e2845.jpg'),
(14,'Mini Bolo Cenoura com Chocolate','Bolinho caseiro de cenoura, acompanha calda de chocolate e granulado.',17.00,1,3,'/uploads/produtos/6abb776c-81d3-48a3-a3d9-76f0b195ee09.jpg'),
(14,'Mini Bolo Chocolatudo','Massa de chocolate, cobertura de ganache de chocolate.',19.00,1,3,'/uploads/produtos/21429a2d-9aab-4115-90ba-7820d24db9c0.jpg'),
-- EVENTO MODLOS / MODLUS (bebidas)
(14,'Catpuccino Brasileiro','Cremoso, doce e de textura impecável, com um sabor único e reconfortante. Popularmente conhecido como Cappuccino Brasileiro.',0.00,0,1,'/uploads/produtos/9e398d0c-e685-41e5-b4d0-52548cc43d48.jpg'),
-- PROMOS DA SEMANA
(14,'REFIL Café Coado (promo de quarta)','Café especial 100% arábica, com notas de chocolate e doce de leite com tons de nozes. Coado no V60, possui acidez cítrica, corpo médio e finalização média.',9.00,1,1,'/uploads/produtos/59afecf4-4a4d-4788-b3d7-46c9eb884171.jpg'),
(14,'Pães de Queijo Mini EM DOBRO (promo de quinta)','Porção com 4 unidades. Peça adicional de molho se preferir.',8.00,1,2,'/uploads/produtos/a0fcd198-4fca-4188-afb7-25c80aff0891.jpg'),
(14,'Café Coado EM DOBRO (promo de quinta)','Café especial 100% arábica, com notas de chocolate e doce de leite com tons de nozes. Coado no V60, possui acidez cítrica, corpo médio e finalização média.',9.00,1,1,'/uploads/produtos/59afecf4-4a4d-4788-b3d7-46c9eb884171.jpg'),
(14,'Madeleines EM DOBRO (promo de quinta)','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados. Um clássico francês irresistível.',15.00,1,3,'/uploads/produtos/102a139f-6554-4f39-b17b-02ff713d0179.jpg'),
(14,'Madeleines GRÁTIS na compra de um croque (promo de sexta)','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados. Um clássico francês irresistível.',0.00,0,3,'/uploads/produtos/102a139f-6554-4f39-b17b-02ff713d0179.jpg'),
-- EVENTO MODLOS - COMIDINHAS
(14,'Mini Toast Ovos','Mini Toast de ovos mexidos com farofa de bacon',0.00,0,6,'/uploads/produtos/b2d5f1ce25d1f4c1dafa670bb8fbd59f.jpg'),
(14,'Mini Toast Tomate Confit','Mini Toast de tomate confitado, queijo e molho pesto artesanal.',0.00,0,6,'/uploads/produtos/b8d8d00a-f100-4dd3-9463-39b721fbf281.jpg'),
(14,'Mini Croque Madame','Pão de forma, presunto, queijo muçarela, molho bechamel e ovo com gema mole. Completo e delicioso.',0.00,0,6,'/uploads/produtos/07cc40e5-7b13-4dda-aa38-2e1c4d8be09f.jpg'),
(14,'Mini Croissant Cupim Desfiado','Croissant recheado com queijo canastra, cupim desfiado e molho pesto. Sabor irresistível.',0.00,0,5,'/uploads/produtos/b243756e-7c61-438d-982d-cc377d98fc99.jpg'),
(14,'Mini Croissant de Frango Desfiado','Croissant recheado com frango desfiado, requeijão e cheiro verde. Simplesmente delicioso.',0.00,0,5,'/uploads/produtos/b17c8bd5-099a-4829-a93f-f55c3f5cad11.jpg'),
(14,'Mini Croissant de Parma','Croissant recheado com presunto Parma, tomate confit, cream cheese e molho pesto.',0.00,0,5,'/uploads/produtos/cf07c59d-8d49-402c-82a2-efea66aed8c9.jpg'),
-- EVENTO MODLUS - SOBREMESAS
(14,'Mini Cheesecake Doce de Leite','Mini Cheesecake de mousse de doce de leite com chocolate',0.00,0,3,'/uploads/produtos/36b1678d-b71d-4e17-9c77-026a0490597c.jpg'),
(14,'Mini Cheesecake Frutas Vermelhas','Mini Cheesecake de frutas vermelhas',0.00,0,3,'/uploads/produtos/4916d19d-70cd-407c-86ce-24855d1e5498.jpg'),
(14,'Bombom Aberto Uva','Bombom aberto de uva com creme branco e ganache de chocolate meio amargo.',0.00,0,3,'/uploads/produtos/2e651d83-a861-417d-ad47-7f6aed6ddb2f.jpg'),
(14,'Mini Folhado Merengue','Massa folhada de merengue',0.00,0,3,'/uploads/produtos/f0996c20-f8b1-422b-9015-569647e93929.jpg'),
    -- LANCHES
(13,'Brunch Le Crocant','3 ovos mexidos, com três fatias de bacon premium e um pão na chapa.',16.90,1,5,''),
(13,'Toast de Filé Mignon','Filé mignon, parmesão e molho de salsinha. Tempo de preparo: 25 minutos.',36.00,1,6,''),
(13,'Toast de Parma','Ovos mexidos, parma, sour cream e amêndoas laminadas. Tempo de preparo: 20 minutos.',36.00,1,6,''),
(13,'Filé Mignon ao Molho de Parmesão','Suculento filé mignon ao molho de parmesão. Tempo de preparo: 25 minutos.',38.90,1,5,''),
(13,'Misto Quente','3 fatias de pão de forma, 2 fatias de mussarela e 2 fatias de presunto.',16.50,1,6,''),
(13,'Ovos Mexidos na Chapa','3 ovos mexidos na chapa, feitos com manteiga de leite.',9.90,1,5,''),
(13,'Pão do Broto','Pão francês sem miolo, 2 fatias de mussarela e 2 fatias de presunto, na chapa.',11.90,1,6,''),
(13,'Pão do Presidente Fonseca','Inspirado em um cliente muito querido, derivado do Pão do Broto.',16.90,1,6,''),
(13,'Pão Francês com Manteiga na Chapa','Pão francês com manteiga na chapa.',3.90,1,2,''),
(13,'Pão Francês com Presunto e Muçarela na Chapa','Pão francês, com 2 fatias de presunto e 2 fatias de mussarela, na chapa.',11.90,1,6,''),
(13,'Pão Francês com Manteiga Frio','Pão francês com manteiga.',3.50,1,2,''),
(13,'3 Mini Pão de Queijo Recheado','3 pães de queijo recheados com presunto e mussarela na chapa.',11.90,1,2,''),
(13,'Pão Francês com Ovo na Chapa','Pão francês com 1 ovo, na chapa.',6.90,1,6,''),
(13,'Pão Francês com Mussarela na Chapa','Pão francês com 3 fatias de mussarela na chapa.',11.90,1,6,''),
(13,'Pão Francês com Ovo e Mussarela','Pão francês com 1 ovo e 3 fatias de mussarela, na chapa.',11.50,1,6,''),
(13,'Pão Francês com Queijo Minas na Chapa','Pão francês com duas fatias de queijo minas fresco, na chapa.',20.90,1,6,''),
(13,'Pão Francês com Peito de Peru e Queijo Minas na Chapa','Pão francês, com duas fatias de queijo minas fresco e duas fatias de peito de peru, na chapa.',22.90,1,6,''),
(13,'Pão Francês com Requeijão na Chapa','Pão francês com requeijão, na chapa.',9.90,1,6,''),
(13,'Pão Francês com Requeijão sem Chapa','Pão francês com requeijão.',5.90,1,6,''),
(13,'Pão Francês com Mortadela Defumada na Chapa','Pão francês com 3 fatias de mortadela defumada, na chapa.',8.90,1,6,''),
(13,'Pão Francês com Mortadela Ceratti na Chapa','Pão francês com 3 fatias de mortadela Ceratti, na chapa.',13.90,1,6,''),
(13,'Pão Francês com Filé Mignon, Alface e Tomate','Pão francês com filé mignon, alface e tomate. Tempo de preparo: 25 minutos.',24.90,1,6,''),
(13,'Pão Francês com Pernil, Mussarela, Alface e Tomate','Pão francês com pernil, mussarela, alface e tomate. Tempo de preparo: 25 minutos.',17.90,1,6,''),
(13,'Pão Francês com Linguiça Apimentada','Pão francês com linguiça apimentada. Atenção: linguiça apimentada. Tempo de preparo: 25 minutos.',21.90,1,6,''),
(13,'Buraco Quente','Pão francês com carne moída, milho, ervilha, tomate e mussarela.',19.90,1,6,''),
(13,'Fit Peito de Peru','Pão francês recheado com molho de maionese e mostarda, peito de peru, mussarela e tomate.',14.90,1,6,''),
(13,'Fit Patê de Frango','Pão francês recheado com patê de frango, mussarela, cenoura, alface e tomate.',14.90,1,6,''),
(13,'Fit Pão de Batata','Mini pão de batata recheado com patê de frango, cenoura e alface.',14.90,1,6,''),
(13,'Banana Toast','Pão sem miolo douradinho na chapa, recheado com doce de leite cremoso e mussarela derretida.',0.00,0,6,''),
-- SALGADOS
(13,'Mini Pizza','Mini pizza, unidade.',9.00,1,5,''),
-- PÃO DE QUEIJO, ROSCAS E BROAS
(13,'Rosquinha de Leite Ninho (unidade)','Rosquinha de leite Ninho. Valor unitário.',1.70,1,2,''),
-- CAFÉS DA CASA
(13,'Café Coado Pequeno','Café coado da casa, pequeno.',3.90,1,1,''),
(13,'Café Coado Grande','Café coado da casa, grande.',7.80,1,1,''),
-- CAFÉS ESPRESSOS
(13,'Café Espresso Tradicional','O tradicional café espresso, feito com grãos moídos na hora. 50ml.',9.90,1,1,''),
(13,'Café Espresso Curto','Café espresso tradicional, curto. 30ml.',9.90,1,1,''),
(13,'Café Espresso Duplo','Café espresso tradicional, duplo. 100ml.',15.80,1,1,''),
(13,'Café Macchiato','O tradicional café espresso terminado com crema de leite.',9.90,1,1,''),
(13,'Café Espresso Carioca','Café espresso tradicional, feito com grãos moídos na hora, ao estilo carioca.',7.90,1,1,''),
-- CAPPUCCINOS, MOKACCINOS E ACHOCOLATADOS
(13,'Cappuccino Italiano','Delicioso cappuccino italiano feito à base do café espresso com grãos moídos na hora.',11.50,1,1,''),
(13,'Nestlé Cappuccino Tradicional','Delicioso cappuccino tradicional Nestlé.',11.90,1,1,''),
(13,'Nestlé Cappuccino Alpino','Delicioso cappuccino à base de Chocolate Alpino Nestlé.',11.90,1,1,''),
(13,'Nestlé Mokaccino Dois Frades','Deliciosa bebida cremosa à base de café, leite e Chocolate Dois Frades Nestlé.',11.90,1,1,''),
(13,'Nestlé Achocolatado Nescau','Bebida quente e cremosa à base de achocolatado Nescau Nestlé.',11.90,1,4,''),
(13,'Nestlé Achocolatado Dois Frades','Bebida cremosa à base de chocolate meio amargo Dois Frades Nestlé.',11.90,1,4,''),
(13,'Nestlé Achocolatado Alpino','Bebida quente e cremosa à base de chocolate Alpino.',11.90,1,4,''),
-- CAFÉ COM LEITE
(13,'Café com Leite da Casa','Bebida à base de café coado da casa e leite integral.',7.90,1,1,''),
(13,'Café com Leite Nestlé','Bebida cremosa à base de café e leite Nestlé.',11.90,1,1,''),
-- LEITES
(13,'Leite com Toddy','Leite com Toddy.',10.00,1,4,''),
(13,'Leite Puro Frio ou Quente','Leite puro, frio ou quente.',5.90,1,4,''),
(13,'Nestlé Nescau Gelado','O verdadeiro achocolatado super gelado. Já vem adoçado.',10.00,1,4,''),
(13,'Nestlé Alpino Gelado','O marcante sabor Alpino agora na versão super gelada. Já vem adoçado.',10.00,1,4,''),
(13,'Nestlé Dois Frades Gelado','O sabor intenso do chocolate Dois Frades na versão super gelada. Já vem adoçado.',10.00,1,4,''),
-- CAFÉS GELADOS E SODAS
(13,'Frappé Cappuccino','Bebida gelada à base de cappuccino tradicional, terminada com cobertura de chantilly.',23.90,1,1,''),
(13,'Frappé Chocolate','Bebida gelada à base de leite e chocolate, terminada com cobertura de chantilly.',23.90,1,4,''),
(13,'Soda Maçã Verde','Bebida gelada feita com água gaseificada e xarope aromatizado.',18.50,1,4,''),
(13,'Frappé de Iogurte e Calda de Morango','Bebida gelada à base de iogurte com calda de morango, terminada com cobertura de chantilly.',25.90,1,4,''),
-- VITAMINAS
(13,'Vitamina Morango com Leite 400ml','Vitamina de morango com leite, 400ml.',20.00,1,4,''),
(13,'Vitamina de Banana com Leite 400ml','Vitamina de banana com leite, 400ml.',20.00,1,4,''),
(13,'Vitamina de Banana com Morango com Leite 400ml','Vitamina de banana com morango com leite, 400ml.',20.00,1,4,''),
-- ENERGÉTICOS
(13,'Monster Green 473ml','Energético não alcoólico, 473ml.',13.90,1,4,''),
-- SUCOS
(13,'Suco de Laranja 400ml','Suco de laranja, 400ml.',14.90,1,4,''),
(13,'Suco de Laranja com Acerola 400ml','Suco de laranja com acerola, à base de polpa de fruta. 400ml.',18.00,1,4,''),
(13,'Suco de Morango 400ml','Suco de morango, 400ml.',18.00,1,4,''),
(13,'Suco de Laranja com Morango 400ml','Suco de laranja com morango, 400ml.',18.00,1,4,''),
(13,'Suco de Acerola 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Abacaxi 400ml','Suco de abacaxi à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco Abacaxi com Hortelã 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Caju 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Cajá 400ml','Suco de cajá à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Frutas Vermelhas 400ml','Suco de morango, amora e framboesa, à base de polpa de frutas. 400ml.',18.00,1,4,''),
(13,'Suco de Maracujá 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco Mix Verde 400ml','Suco à base de polpa de fruta, com abacaxi, kiwi, maçã e hortelã. 400ml.',18.00,1,4,''),
(13,'Suco Funcional Cenoura, Beterraba e Laranja 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco Prats Laranja Integral 330ml','Suco Prats de laranja integral, 330ml.',9.90,1,4,''),
(13,'Suco Del Valle Pêssego 290ml','Suco Del Valle sabor pêssego, 290ml.',5.90,1,4,''),
(13,'Suco Del Valle Uva 290ml','Suco Del Valle sabor uva, 290ml.',5.90,1,4,''),
(13,'Del Valle Manga 290ml','Suco Del Valle sabor manga, 290ml.',5.90,1,4,''),
(13,'Kapo Del Valle Morango 200ml','Kapo Del Valle sabor morango, 200ml.',3.90,1,4,''),
(13,'Kapo Del Valle Uva 200ml','Kapo Del Valle sabor uva, 200ml.',3.90,1,4,''),
(13,'Kapo Del Valle Abacaxi 200ml','Kapo Del Valle sabor abacaxi, 200ml.',3.90,1,4,''),
(13,'Suco de Laranja Integral Pomar 300ml','Suco de laranja integral Pomar, 300ml.',7.00,1,4,''),
-- BEBIDAS LÁCTEAS
(13,'Toddynho 200ml','Toddynho, 200ml.',4.50,1,4,''),
(13,'Nescau 200ml','Nescau, 200ml.',3.90,1,4,''),
(13,'Nescau UHT Chocolate 270ml','Nescau UHT chocolate, 270ml.',8.50,1,4,''),
(13,'Nescafé Choco/Café Smoovlatte 270ml','Nescafé Choco/Café Smoovlatte, 270ml.',8.50,1,4,''),
(13,'Bebida Láctea Chocolate Alpino 280ml','Bebida láctea sabor chocolate Alpino, 280ml.',8.50,1,4,''),
(13,'Bebida Láctea Neston Vitamina 280ml','Bebida láctea Neston Vitamina, 280ml.',8.50,1,4,''),
(13,'YoPro Chocolate Danone 15g Proteína','Bebida láctea YoPro chocolate Danone, 15g de proteína.',16.90,1,4,''),
-- REFRIGERANTES
(13,'Guaraná Mineiro Baby 250ml','Guaraná Mineiro, 250ml.',2.50,1,4,''),
(13,'Guaraná Mineiro Zero 250ml','Guaraná Mineiro Zero, 250ml.',2.50,1,4,''),
(13,'Coca-Cola Original 310ml','Coca-Cola original, 310ml.',5.50,1,4,''),
(13,'Coca-Cola Zero 310ml','Coca-Cola Zero, 310ml.',5.50,1,4,''),
(13,'Sprite 310ml','Sprite, 310ml.',5.50,1,4,''),
(13,'Fanta Laranja 310ml','Fanta Laranja, 310ml.',5.50,1,4,''),
(13,'Fanta Uva 310ml','Fanta Uva, 310ml.',5.50,1,4,''),
(13,'Schweppes Citrus','Schweppes Citrus.',5.50,1,4,''),
(13,'H2OH! Limão','H2OH! sabor limão.',5.90,1,4,''),
(13,'H2OH! Limoneto 500ml','H2OH! Limoneto, 500ml.',5.90,1,4,''),
(13,'Coca-Cola Original 600ml','Coca-Cola original, 600ml.',6.50,1,4,''),
(13,'Coca-Cola Zero Açúcares 600ml','Coca-Cola Zero Açúcares, 600ml.',6.50,1,4,''),
(13,'Guaraná Mineiro 600ml','Guaraná Mineiro, 600ml.',5.50,1,4,''),
-- ÁGUAS
(13,'Água Mineral Mineiro sem Gás 500ml','Água mineral Mineiro sem gás, 500ml.',3.00,1,4,''),
(13,'Água Mineral Mineiro com Gás 500ml','Água mineral Mineiro com gás, 500ml.',3.00,1,4,''),
(13,'Água Mineral Natural Prata 510ml','Água mineral natural Prata, 510ml.',4.90,1,4,''),
(13,'Água Mineral com Gás Prata 510ml','Água mineral com gás Prata, 510ml.',4.90,1,4,''),
-- SOBREMESAS
(13,'Salada de Frutas','Salada de frutas.',11.90,1,3,''),
(13,'Pudim de Leite Condensado (unidade)','Pudim de leite condensado, unidade.',12.00,1,3,''),
(13,'Sobremesas Variadas','Consulte disponibilidade de sabores.',16.00,1,3,''),
(13,'Brownie com Sorvete de Creme','1 fatia do nosso delicioso brownie de chocolate com castanhas, acompanhado de uma refrescante bola de sorvete de creme.',25.90,1,3,''),
-- CERVEJAS
(13,'Stella Artois LN 269ml','Cerveja Stella Artois long neck, 269ml.',7.50,1,4,''),
(13,'Heineken 250ml','Cerveja Heineken, 250ml.',6.90,1,4,''),
(13,'Corona 330ml','Cerveja Corona, 330ml.',12.90,1,4,''),
(13,'Eisenbahn Pilsen 355ml','Cerveja Eisenbahn Pilsen, 355ml.',6.50,1,4,''),
(13,'Eisenbahn American IPA 355ml','Cerveja Eisenbahn American IPA, 355ml.',8.50,1,4,''),
(13,'Budweiser 330ml','Cerveja Budweiser, 330ml.',7.90,1,4,''),
-- PETIT (acompanha Parfait da Casa, Café da Casa 150ml ou Suco de Laranja Petit 150ml)
(16,'Petit Da Casa','Sourdough tostado, ovos mexidos cremosos com queijo Emmental e bacon artesanal crocante. Com Parfait da Casa e uma bebida.',58.00,1,6,''),
(16,'Petit Paris','Croissant artesanal com presunto fino, muçarela de búfala, rúcula, tomate confit e creme Dijon. Com Parfait da Casa e uma bebida.',60.00,1,6,''),
(16,'Petit Milano','Croissant artesanal gratinado com presunto fino, blend de queijos, molho béchamel e parmesão, finalizado ao forno. Com Parfait da Casa e uma bebida.',56.00,1,6,''),
(16,'Petit Fiorentina','Toast de sourdough com creme de ricota, cogumelos frescos salteados, tomate confit, ervas frescas e parmesão. Com Parfait da Casa e uma bebida.',62.00,1,6,''),
-- DUO, PARA COMPARTILHAR
(16,'Duo da Casa','Dois sourdoughs tostados com ovos mexidos cremosos, queijo Emmental e bacon artesanal crocante. Com dois Parfaits da Casa e duas bebidas.',98.00,1,6,''),
(16,'Duo Paris','Dois croissants artesanais com presunto fino, muçarela de búfala, rúcula, tomate confit e creme Dijon. Com dois Parfaits da Casa e duas bebidas.',110.00,1,6,''),
-- ADICIONAIS
(16,'Avocado Fresco (adicional Petit)','Fatias de avocado fresco.',10.00,1,NULL,''),
-- PARFAIT
(16,'Parfait da Casa','Iogurte cremoso, granola artesanal e frutas da estação. Vegetariano.',26.00,1,3,'/uploads/produtos/92d6fe5d-7f17-4865-8e5c-7aee228db26e.jpg'),
(16,'Frutas da Estação','Seleção de frutas frescas, conforme disponibilidade. Vegetariano.',22.00,1,3,''),
-- BRUNCH & EGGS
(16,'Croque Madame','Pão brioche, presunto, queijo prato, béchamel, parmesão e ovo poché.',56.00,1,6,'/uploads/produtos/da84ce86-fb57-4ca6-9f2d-68b05583b32f.jpg'),
(16,'Croque Monsieur','Pão brioche, presunto, queijo prato, béchamel e parmesão.',50.00,1,6,'/uploads/produtos/3beb5c06-a731-4b04-b80e-e344b156d6c6.jpg'),
(16,'Pulled Pork','English muffin com costela suína prensada, queijo minas, bacon crocante e BBQ de goiabada com Jack Daniel''s Honey.',54.00,1,6,''),
(16,'Maison Pastrami (Ciabatta)','Carne bovina defumada, requeijão, rúcula, béchamel de gorgonzola e geleia de abacaxi, na ciabatta.',58.00,1,6,'/uploads/produtos/3679a1a9-a212-414a-bdd4-12ef38ffcd1f.jpg'),
(16,'Maison Pastrami (Croissant)','Carne bovina defumada, requeijão, rúcula, béchamel de gorgonzola e geleia de abacaxi, no croissant.',62.00,1,6,'/uploads/produtos/3679a1a9-a212-414a-bdd4-12ef38ffcd1f.jpg'),
(16,'Shakshuka','Tomate confit e ovo poché. Acompanha duas fatias de pão da casa. Vegetariano.',56.00,1,5,'/uploads/produtos/7af3b6d8-1ae4-460f-b328-59784bfd8449.jpg'),
(16,'Omelete Maison','Três ovos, béchamel, crispy de parma e azeite de ervas.',44.00,1,5,'/uploads/produtos/f739a022-c6f3-4c2b-889e-5784eec181a5.jpg'),
(16,'Ovos Mexidos Spéciale (Baguette)','Três ovos caipira, queijo Emmental, bacon, sal do Himalaia e pimenta-do-reino. Com baguette.',44.00,1,5,'/uploads/produtos/448de5d9-4ad2-4b3e-96d5-3cc8483487cc.jpg'),
(16,'Ovos Mexidos Spéciale (Croissant)','Três ovos caipira, queijo Emmental, bacon, sal do Himalaia e pimenta-do-reino. Com croissant.',48.00,1,5,'/uploads/produtos/448de5d9-4ad2-4b3e-96d5-3cc8483487cc.jpg'),
(16,'Benedict Petit','English muffin, ovo poché, molho hollandaise e presunto ou parma. Acompanha rúcula. Petit: um muffin e um ovo.',50.00,1,5,''),
(16,'Benedict Grand','English muffin, ovo poché, molho hollandaise e presunto ou parma. Acompanha rúcula. Grand: dois muffins e dois ovos.',58.00,1,5,''),
(16,'Benedict Gravlax Petit','English muffin, ovo poché, molho hollandaise e salmão curado da casa com dill e alcaparras. Petit: um muffin e um ovo.',62.00,1,5,''),
(16,'Benedict Gravlax Grand','English muffin, ovo poché, molho hollandaise e salmão curado da casa com dill e alcaparras. Grand: dois muffins e dois ovos.',70.00,1,5,''),
-- QUICHES (individuais, servidas mornas)
(16,'Quiche Abóbora Assada & Gorgonzola','Quiche individual servida morna. Abóbora assada, cebola agridoce e gorgonzola. Vegetariano.',22.00,1,5,''),
(16,'Quiche Frango Cremoso','Quiche individual servida morna. Frango desfiado, requeijão cremoso, salsa, cebolinha e páprica defumada.',24.00,1,5,''),
(16,'Quiche Mineiridade','Quiche individual servida morna. Carne suína de lata, queijo Canastra curado e cebola, com geleia da casa.',26.00,1,5,''),
(16,'Quiche Caprese','Quiche individual servida morna. Tomate, muçarela de búfala e pesto. Vegetariano.',26.00,1,5,''),
(16,'Quiche Brasato da Casa','Quiche individual servida morna. Carne de panela braseada no vinho tinto com requeijão cremoso.',28.00,1,5,''),
(16,'Quiche Brie Dourado','Quiche individual servida morna. Brie, cebola caramelizada no balsâmico e tomilho fresco. Vegetariano.',30.00,1,5,''),
(16,'Salada Petit (adicional à quiche)','Mix de folhas, para acompanhar a quiche.',2.00,1,5,''),
-- SANDUÍCHES FRIOS
(16,'Croissant Caprese','Croissant, creme de ricota com ervas, tomate, muçarela de búfala e pesto. Vegetariano.',46.00,1,6,''),
(16,'Carpaccio Donna (Sanduíche)','Ciabatta, carpaccio de filé-mignon, creme de queijo, alcaparras, rúcula baby e balsâmico reduzido.',62.00,1,6,''),
(16,'Salmão in Natura','Croissant, cream cheese, avocado, salmão, rúcula e molho da casa.',60.00,1,6,'/uploads/produtos/c54e26c1-e330-41e6-b074-96b56c3a09b7.jpg'),
-- CLÁSSICOS DA CASA
(16,'Bauru Maison','Pão brioche, presunto, queijo prato, tomate fresco, pasta de ervas da casa e creme Dijon.',44.00,1,6,'/uploads/produtos/0865a4c3-5990-4426-8006-a484f9c84cbf.jpg'),
(16,'Misto Artesanal','Pão brioche, presunto, queijo prato, pasta de ervas da casa e creme Dijon.',40.00,1,6,'/uploads/produtos/293d0a68-e46f-40b6-bf57-72fb5cb8f907.jpg'),
(16,'Cesta de Mini Pães de Queijo','Blend de parmesão, meia cura e Canastra, com ovos caipira. 5 unidades. Vegetariano.',22.00,1,2,'/uploads/produtos/f7b1cae8-d57e-446e-9990-09b93d8f13a1.jpg'),
-- NA CHAPA (duas fatias, com manteiga de ervas ou tradicional)
(16,'Baguette na Chapa','Duas fatias, com manteiga de ervas ou tradicional.',28.00,1,2,''),
(16,'Baguette na Chapa com Requeijão','Duas fatias, com manteiga de ervas ou tradicional, e requeijão.',34.00,1,2,''),
(16,'Brioche na Chapa','Duas fatias, com manteiga de ervas ou tradicional.',26.00,1,2,''),
(16,'Brioche na Chapa com Requeijão','Duas fatias, com manteiga de ervas ou tradicional, e requeijão.',32.00,1,2,''),
(16,'Croissant na Chapa','Croissant com manteiga de ervas ou tradicional.',30.00,1,2,''),
(16,'Croissant na Chapa com Requeijão','Croissant com manteiga de ervas ou tradicional, e requeijão.',36.00,1,2,''),
-- EXTRAS
(16,'Avocado (extra)','Fatias de avocado.',12.00,1,NULL,''),
(16,'Bacon artesanal (extra)','2 fatias.',8.00,1,NULL,''),
(16,'Ovos caipira (extra)','2 unidades.',10.00,1,NULL,''),
(16,'Queijo meia cura (extra)','2 fatias.',6.00,1,NULL,''),
(16,'Manteiga da casa ou tradicional (extra)','15 g.',8.00,1,NULL,''),
(16,'Geleia de abacaxi com pimenta (extra)','20 g.',6.00,1,NULL,''),
(16,'Geleia de frutas vermelhas (extra)','30 g.',8.00,1,NULL,''),
(16,'Mel orgânico (extra)','Mel orgânico.',6.00,1,NULL,''),
(16,'Requeijão (extra)','Requeijão.',6.00,1,NULL,''),
-- SOBREMESAS
(16,'Petit Gâteau du Chef','Chocolate belga com sorbet de maracujá, ganache de café, tuile crocante e terra de chocolate.',36.00,1,3,''),
(16,'Floresta Negra da Casa','Floresta Negra da casa.',48.00,1,3,''),
-- MENU EXPERIÊNCIA DA CASA
(16,'Menu Experiência da Casa','Salada Petit + prato principal + Petit Gâteau. Entrada (escolha uma): Jardim de Burrata ou Pera ao Sol. Principal (escolha um): Tilápia Siciliana com risoto de limão-siciliano, Ossobuco da Casa com risoto de parmesão e jus, Espaguete al Ragù ou Cabotiá Dourada (vegetariano).',98.00,1,5,''),
(16,'Menu Experiência da Casa com Coca-Cola ou suco','Menu Experiência da Casa (salada petit + prato principal + Petit Gâteau) com Coca-Cola ou suco incluso.',112.00,1,5,''),
-- SALADAS
(16,'Jardim de Burrata Petit','Burrata, tomates coloridos assados, folhas, pesto de manjericão, castanhas tostadas e redução balsâmica. Vegetariano.',28.00,1,5,''),
(16,'Jardim de Burrata Tradicional','Burrata, tomates coloridos assados, folhas, pesto de manjericão, castanhas tostadas e redução balsâmica. Vegetariano.',48.00,1,5,''),
(16,'Pera ao Sol Petit','Mix de folhas, pera caramelizada, creme de gorgonzola, nozes tostadas e molho de mostarda e mel da casa. Vegetariano.',27.00,1,5,''),
(16,'Pera ao Sol Tradicional','Mix de folhas, pera caramelizada, creme de gorgonzola, nozes tostadas e molho de mostarda e mel da casa. Vegetariano.',46.00,1,5,''),
-- MASSAS
(16,'Espaguete Ao Sugo','Espaguete fresco com molho ao sugo, manteiga, parmesão e manjericão. Vegetariano.',38.00,1,5,''),
(16,'Espaguete Ao Pesto','Espaguete fresco com pesto de manjericão, parmesão e castanhas tostadas. Vegetariano.',40.00,1,5,''),
(16,'Espaguete À Fonduta','Espaguete fresco com fonduta de parmesão, pimenta branca e pangrattato. Vegetariano.',44.00,1,5,''),
-- RISOTOS
(16,'Risoto de Parmesão','Carnaroli, manteiga, parmesão curado, pimenta branca e noz-moscada. Servido all''onda. Vegetariano.',42.00,1,5,''),
(16,'Risoto de Limão-Siciliano','Risoto de parmesão com suco e raspas de limão-siciliano e azeite verde. Servido all''onda. Vegetariano.',44.00,1,5,''),
(16,'Risoto Funghi com Filé-Mignon','Filé-mignon, cogumelos Paris e shiitake, jus de vinho, parmesão e pangrattato. Servido all''onda.',98.00,1,5,''),
(16,'Risoto Cítrico de Camarão','Camarões, bisque concentrada, tomate confit, limão-siciliano e azeite verde. Servido all''onda.',96.00,1,5,''),
-- CLÁSSICOS
(16,'Cabotiá Dourada','Tortellini de abóbora cabotiá assada, béchamel de sálvia e limão, manteiga noisette e sementes de abóbora. Vegetariano.',68.00,1,5,''),
(16,'Braseado do Cerrado','Ravioli de ossobuco braseado no vinho tinto, jus de vinho com mostarda à l''ancienne e gremolata.',78.00,1,5,''),
(16,'Espaguete al Ragù','Espaguete fresco, ragù de ossobuco, sugo, jus de vinho, parmesão e gremolata.',74.00,1,5,''),
(16,'Puttanesca Mediterrânea','Espaguete fresco, sugo, azeitonas pretas, alcaparras, anchovas, alho, pimenta calabresa e salsa.',62.00,1,5,''),
(16,'Tilápia à Siciliana','Tilápia grelhada, risoto cremoso de limão-siciliano, farofa crocante de pão artesanal e azeite verde.',74.00,1,5,''),
-- ADICIONE UMA PROTEÍNA
(16,'Adicional Mignon ao Vinho','Filé-mignon selado, jus de vinho e cebola glaceada. Para acompanhar saladas, massas e risotos.',45.00,1,5,''),
(16,'Adicional Salmão Dourado','Pele crocante, manteiga de ervas e limão. Para acompanhar saladas, massas e risotos.',49.00,1,5,''),
(16,'Adicional Camarões Verdes','Alho, manteiga cítrica e azeite verde. Para acompanhar saladas, massas e risotos.',47.00,1,5,''),
(16,'Adicional Ossobuco Prensado','Braseado no vinho, jus e cebola glaceada. Para acompanhar saladas, massas e risotos.',43.00,1,5,''),
(16,'Adicional Tilápia Siciliana','Manteiga de ervas e alcaparras. Para acompanhar saladas, massas e risotos.',35.00,1,5,''),
-- PARA COMPARTILHAR
(16,'Tábua de Frios','Salaminho hamburguês, presunto Parma e copa-lombo; brie, gouda e parmesão. Acompanha patê de tomate seco da casa, geleia artesanal, frutas da estação, uva verde assada no aceto balsâmico e pães artesanais tostados.',149.00,1,5,''),
-- APERITIVOS
(16,'Carpaccio Donna (Aperitivo)','Lâminas finas de filé-mignon, creme de parmesão, alcaparras crocantes, parmesão em lascas e rúcula baby.',77.00,1,5,''),
(16,'Burrata della Casa','Burrata, tomates confitados, pesto, castanhas, manjericão e pão de fermentação natural. Vegetariano.',54.00,1,5,''),
(16,'Arancini do Cerrado','Cinco arancini de ragù de ossobuco, servidos com aioli.',42.00,1,5,''),
(16,'Croquete de Pernil Defumado','Cinco croquetes de pernil defumado, servidos com geleia da casa.',44.00,1,5,''),
(16,'Croquete de Cabotiá & Carne-Seca','Cinco croquetes de cabotiá com carne-seca desfiada e queijo coalho, servidos com aioli de ervas.',46.00,1,5,''),
(16,'Mezzelune de Brie','Cinco mini pastéis de brie com fio de mel e tomilho. Vegetariano.',48.00,1,5,''),
-- PANINI
(16,'Panino di Filetto','Ciabatta, mignon em tiras, cebola glaceada, creme de parmesão, jus de vinho e rúcula.',57.00,1,6,''),
(16,'Panino di Salsiccia','Releitura do choripán: ciabatta, linguiça suína artesanal, pimentões, picles de cebola roxa e mostarda Dijon.',46.00,1,6,''),
(16,'Panino Canastra Dourado','Pão de fermentação natural, Canastra derretido, cebola caramelizada, geleia da casa e tomilho. Vegetariano.',44.00,1,6,''),
-- DRINKS & SPRITZ
(16,'Aperol Spritz','Aperol Spritz.',39.00,1,4,''),
(16,'Gin Tônica','Gin Tônica.',39.00,1,4,''),
(16,'Negroni','Negroni.',42.00,1,4,''),
(16,'Espresso Martini','Espresso Martini.',42.00,1,4,''),
(16,'Moscow Mule','Moscow Mule.',38.00,1,4,''),
(16,'Mojito','Mojito.',36.00,1,4,''),
(16,'Caipirinha ou Caipivodka','Sabores: maracujá com gengibre, limão taiti com manjericão ou morango.',34.00,1,4,''),
(16,'Campari','Campari.',32.00,1,4,''),
(16,'Mimosa','Mimosa.',32.00,1,4,''),
(16,'Clericô','Clericô, taça.',37.00,1,4,''),
-- PÃES DE FERMENTAÇÃO NATURAL (sem preço no menu)
(16,'Pão da Casa','Clássico de levain, miolo macio e casca crocante.',0.00,0,2,'/uploads/produtos/d0f38e3a-de3d-419d-ac88-af79e4f9d42d.jpg'),
(16,'Multigrãos','Mix de grãos, sabor profundo e textura rústica.',0.00,0,2,'/uploads/produtos/4d73d462-76f8-4c36-9d64-264efebd0225.jpg'),
(16,'Pão de Azeitonas','Longa fermentação com azeitonas selecionadas.',0.00,0,2,'/uploads/produtos/4342d834-9dbb-4eb9-994d-9663ae8cc728.jpg'),
-- CLÁSSICOS DE FORNO (sem preço no menu)
(16,'Ciabatta','Leve, aerada e com interior alveolado.',0.00,0,2,'/uploads/produtos/d34a59f0-9e6a-4ce9-a425-54d02f322da1.jpg'),
(16,'Baguette','Clássica artesanal, casca crocante e miolo leve.',0.00,0,2,'/uploads/produtos/9819acb2-ee8e-4546-988e-c2fe22cdd46b.jpg'),
(16,'Pão de Forma Multigrãos','Macio e nutritivo.',0.00,0,2,''),
(16,'Integral de Fermentação Natural','Sabor intenso e equilibrado.',0.00,0,2,'/uploads/produtos/c8653018-f66e-41ea-9999-36e9f981c119.jpg'),
(16,'Crostini de Focaccia com Ervas','Crocante e aromático.',0.00,0,2,''),
(16,'Torradas de Fermentação Natural','Feitas a partir de pães especiais.',0.00,0,2,''),
-- LINHA RESERVA (sem preço no menu)
(16,'Pão 100% Integral Reserva','Fermentação natural, sabor robusto e alta hidratação. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Damasco & Gorgonzola','Equilíbrio entre o doce e a intensidade. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Calabresa & Azeitonas','Sabor marcante com toque mediterrâneo. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Focaccia Flor de Sal & Alecrim','Macia, aromática e com azeite selecionado. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Focaccia Tomate Confit & Canastra','Suculenta e intensa, com ingredientes artesanais. Edição especial, produção limitada.',0.00,0,2,''),
-- VIENNOISERIE - FOLHADOS (sem preço no menu)
(16,'Croissant','Folhado leve e crocante, com manteiga.',0.00,0,2,'/uploads/produtos/474b2385-3fa8-4527-a3d1-6ebb49aa63a9.jpg'),
(16,'Pain au Chocolat','Equilíbrio entre crocância e maciez.',0.00,0,2,'/uploads/produtos/2fe4e612-9853-4a1f-ae30-af82c004fc31.jpg'),
(16,'Cinnamon Roll','Macio, aromático e levemente especiado.',0.00,0,3,'/uploads/produtos/76cf4783-5832-4473-9211-1ca6c2fddb4b.jpg'),
(16,'Pain aux Raisins','Folhado delicado com creme e uvas-passas.',0.00,0,2,'/uploads/produtos/b2df4854-68c7-482f-b870-b53c015e673b.jpg'),
-- VIENNOISERIE - ASSINATURAS DA CASA (sem preço no menu)
(16,'Croissant de Amêndoas','Rico e delicado.',0.00,0,2,'/uploads/produtos/62139fea-efb6-48eb-99e0-fd2ea06d727d.jpg'),
(16,'Croissant Brie & Pistache','Sofisticado e equilibrado.',0.00,0,2,''),
(16,'Pain au Chocolat com Amêndoas','Intenso e crocante.',0.00,0,2,'/uploads/produtos/cf04629e-e6a5-4b77-ad14-bc9aa8bc6ed3.jpg'),
(16,'Palmier Chocolate Belga','Crocante e caramelizado.',0.00,0,3,''),
(16,'Palmier Pistache','Elegante e aromático.',0.00,0,3,''),
(16,'Cornettos','Macios e recheados com creme de avelã, pâtissière ou pistache.',0.00,0,3,'/uploads/produtos/2a098ce8-1f72-44b7-ba45-f7d2d33a1b2e.jpg'),
-- PREFERIDOS DA CASA (únicos)
(17,'Fatia de Torta Banoffee','Massa crocante! Recheada com doce de leite cremoso e fatias de banana frescas, coberta com chantilly de creme de leite fresco, salpicada com canela. A queridinha da casa!',20.90,1,3,'/uploads/produtos/7dd1685d-c1cc-4668-a78e-7d22d22d1470.webp'),
(17,'Croissant Recheado de Nutella e Morangos','Croissant amanteigado, leve e saboroso, recheado com Nutella e morangos.',33.90,1,3,'/uploads/produtos/a91a12cf-3d4b-4dea-89cf-ae3ad236274e.webp'),
-- SALGADOS
(17,'Fatia de Torta de Frango - Com Catupiry','Deliciosa fatia de torta de frango cremoso com Catupiry.',24.90,1,5,'/uploads/produtos/10c39913-f081-42a8-b027-9a6890b5c67e.webp'),
(17,'Coxinha de Frango - Com Catupiry','Massa de batata sequinha, recheio generoso de frango temperado e Catupiry! Nossa campeã de vendas. 1 unidade.',14.90,1,5,'/uploads/produtos/260f0428-762a-42b2-9bcd-aee6f6d9add2.webp'),
(17,'Coxinha de Costela - Com Massa de Mandioca','Nossa receita de massa de mandioca, costela temperada e Catupiry. 1 unidade.',16.90,1,5,'/uploads/produtos/0b52e9cf-7b0a-40d9-af81-0681053e4473.webp'),
(17,'Esfirra de Carne','Massa fininha, carne de melhor qualidade, com temperos árabes. Contém tomate. 1 unidade.',14.90,1,5,'/uploads/produtos/1a8dc863-f387-445b-a18d-b9c1832e234d.webp'),
(17,'Esfirra de Carne - Com Catupiry e Bacon','Massa fininha, carne de melhor qualidade com temperos árabes, Catupiry e bacon. Contém tomate.',14.90,1,5,'/uploads/produtos/650fd265-8a18-4f4e-a04e-4ba28d4d9db4.webp'),
(17,'Misto Quente - Pão Francês com Presunto, Queijo e Requeijão','Delicioso misto quente no pão francês com presunto, queijo e requeijão.',24.90,1,6,'/uploads/produtos/c31d4d44-6418-4c96-817f-5bd0bd26b32d.webp'),
(17,'Pão de Queijo com Parmesão','Delicioso pão de queijo com parmesão ralado em volta.',9.90,1,2,'/uploads/produtos/756e3c32-02a9-4116-9a9c-9abfb85af98d.webp'),
(17,'Esfirra de Frango - Com Catupiry','Massa fininha e um incrível recheio de frango com Catupiry. Contém tomate no frango! 1 unidade.',14.90,1,5,'/uploads/produtos/e1349855-165c-4af2-b1e2-ff99f72e8fd8.webp'),
(17,'Esfirra de Peito de Peru - Com Cream Cheese e Alho Poró','Massa fininha e um incrível recheio de alho-poró, peito de peru e cream cheese.',14.90,1,5,'/uploads/produtos/a0cd58cb-3915-44ad-aada-b07da9f9440c.webp'),
(17,'Esfirra de Marguerita - Com Catupiry e Manjericão','Massa fininha e um incrível recheio de mussarela, Catupiry, manjericão e tomate. 1 unidade.',14.90,1,5,'/uploads/produtos/1a5236e6-1700-42bf-a443-e5011bba7961.webp'),
(17,'Fatia de Torta de Frango - Com Bacon e Catupiry','Deliciosa fatia de torta de frango cremoso com Catupiry e bacon.',29.77,1,5,'/uploads/produtos/f97bd175-af27-48e5-a96e-c7ebb4daaa35.webp'),
(17,'Fatia de Torta de Frango com Catupiry + Salada com Tomate Cereja','Deliciosa combinação na hora do almoço, da nossa irresistível torta de frango com Catupiry bem temperada e cremosa, acompanhado de salada fresca de rúcula, alface, tomate cereja, amêndoas laminadas e molho da casa.',40.82,1,5,'/uploads/produtos/ad378a22-c133-4b70-9f2f-fa9623babe71.webp'),
(17,'Fatia de Torta de Palmito - Com Catupiry','Deliciosa fatia de torta de palmito cremoso com Catupiry.',22.90,1,5,'/uploads/produtos/5c74e10c-d18b-4d56-94e9-eef35791bea5.webp'),
(17,'Quiche Bacon - Com Mussarela','Deliciosa quiche com um incrível recheio de mussarela e bacon.',14.90,1,5,'/uploads/produtos/43a46f83-8dca-41fd-8191-7f544c243d87.webp'),
(17,'Quiche Queijo - Com Tomate Confit','Deliciosa quiche com um incrível recheio de mussarela e tomate confit.',14.90,1,5,'/uploads/produtos/55ea0039-bbf2-453d-8b8b-daa6d562c1c3.webp'),
(17,'Quiche de Bacon ou Tomate Confit + Salada fresca','Quiche de bacon: massa quebradiça, recheada com parmesão, mussarela e bacon. Quiche de tomate: massa quebradiça, recheada de tomate confit, muito parmesão e mussarela. Acompanha deliciosa salada fresca de rúcula, alface, tomate cereja, amêndoas laminadas e molho da casa.',25.35,1,5,'/uploads/produtos/70950c44-3e4a-4a50-b074-96b56c3a09b7.webp'),
(17,'Pão Francês - Com Manteiga na Chapa','Simples e delicioso, nosso pãozinho francês com manteiga na chapa.',11.70,1,2,'/uploads/produtos/3676595d-2da1-4b33-b258-2e65cee53127.webp'),
(17,'Pão na Chapa com Crosta de Catupiry','Delicioso pão francês com crostinha de Catupiry. 1 unidade, 2 metades.',28.47,1,2,'/uploads/produtos/8f3681df-71c0-4335-8f57-7d60b9afddaf.webp'),
(17,'Croissant com Manteiga','Delicioso croissant com massa folhada, acompanha manteiga artesanal.',20.90,1,2,'/uploads/produtos/46863856-2032-4e6e-b0bf-63bd794f187b.webp'),
(17,'Croissant de Frango com Catupiry - Com Rúcula e Tomate Confit','Massa folhada recheada com Catupiry, frango temperado, mussarela, rúcula e tomates confit.',41.90,1,5,'/uploads/produtos/eca66386-8c18-4c52-a839-cd5725a57e74.webp'),
(17,'Toast Guacamole','Pão de fermentação natural, guacamole, ovo frito com gema mole e bacon frito.',44.90,1,6,'/uploads/produtos/b651723a-f70a-41a6-978d-0a2fa899d8c4.webp'),
(17,'Toast de Frango','Pão de fermentação, frango molhadinho, queijo maçaricado e tomatinhos cereja.',39.90,1,6,'/uploads/produtos/0a5a8ac3-0f4e-4aa0-a39a-53db823ec549.webp'),
(17,'Croissant Costela','Croissant recheado com costela, queijo serra da canastra e cebola crispy.',52.90,1,5,'/uploads/produtos/12e4ecbe-8862-4c29-a38b-b8487ca238a2.webp'),
-- TORTAS, COOKIES & SOBREMESAS
(17,'Cookie de Nutella - Com Massa de Baunilha','Massa de baunilha, recheado de Nutella e deliciosas gotas de chocolate.',25.90,1,3,'/uploads/produtos/30e3c8e8-c3cc-4048-8ffe-fea6047bb56c.webp'),
(17,'Torta Tiramissu (+18) - Creme Mascarponi, Licor de cacau e Café','Creme mascarponi, bolacha champanhe, banhada no vinho do porto, licor de cacau e café, salpicado com cacau 100% belga, para os amantes de café. Não indicamos o consumo para menores de 18 anos por conter licor e vinho.',24.90,1,3,'/uploads/produtos/6f7f9e47-1cf9-403e-bd78-4d58cd8f3d73.webp'),
(17,'Brownie Molhadinho - Com Nutella e Morango','Receita exclusiva da casa. Molhadinho na medida certa, com casquinha fininha e crocante por fora e muitos pedaços de chocolate. Com Nutella e morango. 1 unidade.',16.90,1,3,'/uploads/produtos/5019df77-818e-41ae-ae5a-bb98338fc0e0.webp'),
(17,'Torta Holandesa - Com Chocolate e Splits Callebaut','Massinha crocante com um creme surpresa da chefe, com pedacinhos de chocolate e splits Callebaut! 1 unidade.',16.90,1,3,'/uploads/produtos/f08a8b02-a5db-4262-8556-e2ee7c9abc53.webp'),
(17,'Torta Chocolá - Fatia Com Chocolate Belga Meio Amargo','Torta trufada elaborada com chocolate belga, para amantes de chocolate meio amargo.',29.90,1,3,'/uploads/produtos/e9631ea8-57c4-4045-9e46-57d2332f39bc.webp'),
(17,'Torta de Limão - Com Merengue Italiano','Massa crocante, com recheio de mousseline de limão azedinho no ponto certo, coberto com merengue italiano torradinho!',16.90,1,3,'/uploads/produtos/10322d7a-467c-4aca-9b36-d4a02313ce27.webp'),
(17,'Cookie Red Velvet - Com Chocolate Branco','Massa de baunilha, recheada com chocolate branco e deliciosas gotas de chocolate branco.',24.90,1,3,'/uploads/produtos/19f12c8a-e7ed-4c1f-adf0-93ee2f8c2253.webp'),
(17,'Palha Italiana - Com Brigadeiro Belga e Cacau','Brigadeiro belga e biscoito triturado moldados em tabletes polvilhado com cacau.',15.90,1,3,'/uploads/produtos/b339e4d7-8427-4bbc-83cc-7fd83a5c563f.webp'),
(17,'Waffle de Brigadeiro Belga e Morangos','Massa de waffle, crocante por fora e macia por dentro, coberta por brigadeiro belga e morangos frescos.',37.90,1,3,'/uploads/produtos/034abfc3-b38e-43f3-9c21-7575b801432a.webp'),
(17,'Waffle de Brigadeiro Branco, Banana e Nutella','Massa de waffle crocante, coberta por um delicioso brigadeiro de leite condensado cremoso, bananas e Nutella.',33.90,1,3,'/uploads/produtos/45859c18-ddce-4680-81cc-07fe8cd243b2.webp'),
(17,'Mil Folhas de Morango','Massa folhada, recheada com brigadeiro de leite condensado cremoso e morangos frescos, finalizado salpicado com açúcar de confeiteiro.',28.90,1,3,'/uploads/produtos/067c3b05-9fe1-486c-8449-d78ea3f440dd.webp'),
(17,'Mil Folhas de Chocolate e Morango','Massa folhada, recheada com ganache de chocolate meio amargo, morangos frescos e salpicado com açúcar de confeiteiro.',28.90,1,3,'/uploads/produtos/5d13c42e-0312-4be6-98fb-dc16c1941450.webp'),
(17,'Saint Honoré','Doce francês, feito com massa folhada, carolinas recheadas com creme pâtissière aveludado coberto com caramelo crocante, e merengue italiano.',25.90,1,3,'/uploads/produtos/fb6454ab-98ee-4c19-a98f-9af60e7d2119.webp'),
(17,'Éclair de Musse de Chocolate','Éclair conhecida pela explosão na boca, vem com massa pâte à choux, recheio de mousse de chocolate especial, finalizada no chocolate.',20.90,1,3,'/uploads/produtos/112616c5-5b0b-4328-9679-d20687944a18.webp'),
-- BOLOS
(17,'Bolo Mini-Vulcão de Chocolate - Com Brigadeiro de Leite Ninho','Bolo de chocolate, recheado com brigadeiro belga e uma deliciosa cobertura de brigadeiro de leite Ninho cremoso.',18.90,1,3,'/uploads/produtos/064d81a3-b998-4e5e-a192-74890b82128a.webp'),
(17,'Bolo Mini-Vulcão de Cenoura - Com Brigadeiro Belga','Essa combinação perfeita de bolo de cenoura macio com uma deliciosa cobertura e recheio do nosso irresistível brigadeiro belga!',18.90,1,3,'/uploads/produtos/dd6c82b4-ca69-4aca-9058-f635f1a79bbe.webp'),
(17,'Fatia de Bolo Ninhotella - Com Ganache de Chocolate','Fatia generosa de massa de chocolate fofinha e molhadinha, recheada com uma camada de mousse de Ninho e outra camada de um cremoso brigadeiro gourmet de Nutella, coberto com uma ganache de chocolate nobre incrivelmente aveludada!',36.90,1,3,'/uploads/produtos/95ecac49-ab38-4041-9dfe-247c033e203c.webp'),
(17,'Fatia de Bolo de Leite Ninho - Com Abacaxi e Canela','Generosa fatia de massa fofinha e molhadinha com um delicioso recheio de abacaxi cozido com canela em pau, além do sabor único de Leite Ninho. 1 unidade. Atenção: contém canela.',34.90,1,3,'/uploads/produtos/f6b78382-7c0f-4ac0-8ac3-c74f135f4f06.webp'),
-- BOLOS E SOBREMESAS GRANDES
(17,'Torta Holandesa G - Serve até 12 Pessoas','Massa de biscoito assada, com creme da casa, coberta com uma especial ganache e splits. Peso: aproximadamente 1,100kg. Serve até 12 pessoas.',189.90,1,3,'/uploads/produtos/27aab24c-5685-427c-b4b9-5499b0b6f289.webp'),
-- BEBIDAS: SUCOS & REFRIGERANTES
(17,'Coca-Cola Original 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/257aa8ff-9a3d-4dfb-84a0-9d381531023d.webp'),
(17,'Coca-Cola sem Açúcar 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/b512570f-98b7-4a54-8b7d-2f95551b339f.webp'),
(17,'Suco Natural de Laranja','Suco natural de laranja, 440ml.',15.90,1,4,'/uploads/produtos/078d93af-afe5-49e8-a7aa-dcc13001029c.webp'),
(17,'Suco Natural de Laranja com Morango','Suco natural de laranja com morango, 440ml.',19.90,1,4,'/uploads/produtos/bc6fdff0-3a36-4347-b65d-8680532cd033.webp'),
(17,'Cappuccino Quente Cremoso','Cappuccino quentinho, 200ml. Bebida já adoçada. 1 unidade.',19.90,1,1,'/uploads/produtos/afd96973-1ca7-4e36-b90e-088930cf64c3.webp'),
(17,'Sprite Original 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/c30d30e8-2872-462f-b1df-6408cd6297f1.webp'),
(17,'Sprite Zero 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/c14b153f-aa13-45ff-8a6b-c4b1dd4caf6c.webp'),
(17,'Água com Gás','Água mineral com gás.',7.90,1,4,''),
(17,'H2O Limoneto','H2O sabor limoneto.',8.90,1,4,''),
(17,'Limonada de Coco','Bebida refrescante que combina limão e leite de coco em um sabor leve e tropical.',18.00,1,4,'/uploads/produtos/7ee0c2a5-c1e1-4a72-8cd8-12bee4e46069.webp'),
(17,'H2O Limão','H2O sabor limão.',8.90,1,4,''),
(17,'Orange Coffee','Bebida refrescante que combina suco de laranja e café expresso em um sabor cítrico e marcante.',19.90,1,1,'/uploads/produtos/262d12fc-d8fa-488b-9a64-5fb19cbcfb6a.webp'),
(17,'Iced Latte','Leite bem gelado com uma dose de café expresso e muito gelo.',22.90,1,1,'/uploads/produtos/0d8931c9-314a-4e06-8057-c0afbd98978e.webp'),
(17,'Sodas Italianas','Sabores: Frutas Vermelhas, Maçã Verde ou Limão Siciliano.',18.00,1,4,'/uploads/produtos/2a78bf23-d5d1-45d4-b3d3-64ba31dac53e.webp');
-- =========================================================
-- PRODUTOS - Kantine Matriz (cod_loja = 15) -> 107 produtos
-- Categorias: 1 Cafés | 2 Pães | 3 Doces | 4 Bebidas | 5 Salgados | 6 Sanduíches | 7 Sorvetes | 8 Chocolates | NULL = sem categoria
-- foto_url = '' quando o produto está "sem foto"
-- =========================================================
INSERT INTO Produto (cod_loja, nome, descricao, preco, disponibilidade, cod_categoria, foto_url) VALUES
-- DESTAQUES / CLASSICOS FRANCESES E BRUNCH
(15,'Croissant Arriel (Parma)','Nosso primeiro croissant salgado! Croissant, presunto tipo parma, muçarela de búfala, molho pesto, rúcula e tomate grape.',32.00,1,5,'/uploads/produtos/0d5424b0-6d40-4a67-9d9c-68c3fba8b45a.webp'),
(15,'Quiche de Frango Cremoso','Massa amanteigada recheada com frango cremoso (requeijão). Nossas quiches são feitas com manteiga pura e creme de leite fresco.',24.00,1,5,'/uploads/produtos/6f5b4ee6-40cc-451c-a22a-263b5d8d3370.webp'),
(15,'Quiche de Tomate com Queijo e Alho Poró','Quiche feita com massa briseé, recheada com tomate confitado, alho poró e queijos (Parmesão, mussarela e mussarela de búfala).',24.00,1,5,'/uploads/produtos/f69b711e-82b7-4c69-a31d-a7a2bce10c88.webp'),
(15,'Croissant Brie & Geleia de Cebola Roxa','Croissant com queijo brie derretido, geleia de cebola roxa artesanal e lâminas de amêndoas. Equilíbrio perfeito entre o amanteigado, o doce e o salgado.',28.00,1,5,'/uploads/produtos/74b97393-8412-4f91-b558-835c43c9ab4f.webp'),
(15,'Quiche Lorraine','Um clássico da culinária francesa, originária da região da Lorena (Alsácia-Lorena). Feita com massa briseé recheada bacon e queijo Gruyère.',24.00,1,5,'/uploads/produtos/d01deffa-f9a8-41fa-9b20-dfdbec7c4807.webp'),
(15,'Croissant Tradicional','O produto mais famoso da Kantine. Feito com farinha francesa e pura manteiga.',13.00,1,2,'/uploads/produtos/7d0f04a7-e63d-4f64-ae0e-378f2633b7e2.webp'),
(15,'Croissant de Frango','Um dos favoritos. Recheio suculento de frango desfiado com queijo muçarela e requeijão.',29.00,1,5,'/uploads/produtos/e6372619-5ac7-4f54-8be0-5e942e3a0a23.webp'),
(15,'Croissant Ragoût de Carne Seca','Uma releitura "Brasil-França" com carne seca desfiada, molho cremoso de queijo, muçarela, toque de mostarda Dijon, picles agridoce, rúcula e tomate grape.',32.00,1,5,'/uploads/produtos/97698316-1160-46ee-acdf-4d490753ae55.webp'),
(15,'Croissant de Presunto e Queijo','Croissant recheado com presunto, queijo muçarela e requeijão.',27.00,1,5,'/uploads/produtos/0835a9b2-de00-439e-a772-cbb261d4bdb7.webp'),
(15,'Croissant de Brie com Mel','Croissant recheado com queijo brie derretido e finalizado com mel.',27.00,1,5,'/uploads/produtos/be9cf17a-ab39-40b2-b95b-09726d776e10.webp'),
(15,'Croissant de Brie com Pesto','Croissant recheado com queijo brie derretido e toque de molho pesto. *Imagem ilustrativa - o pesto vai apenas dentro do croissant*',27.00,1,5,'/uploads/produtos/a99849f5-0478-4e36-ba6e-474670d7940c.webp'),
(15,'Croque Monsieur','O clássico sanduíche francês. Nossa versão vai presunto, muçarela e molho mornay (com queijo Gruyère) no brioche artesanal tostado.',31.00,1,6,'/uploads/produtos/9cd1e1a7-46b4-442d-b27a-4005290f26b2.webp'),
(15,'Baconroll','Massa folheada recheada com bacon e mel.',18.00,1,5,''),
(15,'Croissant de Cogumelos','Croissant recheado com cogumelos no molho mornay (queijo Gruyère) e queijo muçarela. É uma ótima opção para os vegetarianos! Cogumelos utilizados: shimeji, shitake e paris.',29.00,1,5,'/uploads/produtos/d1ab7a63-c7ba-4f6e-8482-69b8e024b246.webp'),
(15,'Croissant Tostado com Requeijão','Croissant tostado com uma casquinha douradinha de queijo e requeijão por dentro.',29.00,1,5,'/uploads/produtos/35184581-f4d2-4019-95d0-41246fc0e488.webp'),
(15,'Bagel Milano','Bagel tostado, recheado com salaminho italiano, requeijão cremoso, picles agridoce, tomate grape e rúcula fresca, finalizado com um toque de mostarda Dijon. Uma combinação irresistível de sabores e texturas!',36.00,1,6,'/uploads/produtos/24f8c8c6-bd3a-4ad9-87e5-7d799ea108c8.webp'),
(15,'Croissant de Eggs & Bacon','Croissant recheado com ovos mexidos cremosos e bacon.',29.00,1,5,'/uploads/produtos/fc205bec-4f5a-40b7-b194-54b008793169.webp'),
(15,'NY Bagel Parma','Parma, muçarela, picles agridoce e mostarda — intenso e marcante.',35.00,1,6,'/uploads/produtos/dede5e09-7686-4c22-a36a-557122d2c12e.webp'),
(15,'LOX Bagel (Salmão)','Salmão curado, Requeijão, alcaparras, cebola roxa e tomate — clássico nova-iorquino.',38.00,1,6,'/uploads/produtos/7138f084-91c2-4a00-b269-0059baee1f41.webp'),
(15,'Croissant de Queijo Quente','Croissant recheado com queijo mussarela e um toque de requeijão.',27.00,1,5,''),

-- PÂTISSERIE FRANCESA & SOBREMESAS
(15,'Choux de Morango','Choux (massa tipo carolina) recheada com morangos frescos, creme de leite fresco batido e creme Kantine! Absurdamente maravilhosa!!',24.00,1,3,'/uploads/produtos/5eee0bd3-c14a-4698-aad8-4ee09f4423e1.webp'),
(15,'Bolo de Pote Prestígio','Bolo no pote de Coco e Chocolate',24.00,1,3,'/uploads/produtos/4add6241-3a25-4e75-8942-505314324db7.webp'),
(15,'Fatia Três Chocolates','Uma das maiores queridinhas dos Kantiners: base de brownie de chocolate e mousse de chocolate meio amargo, ao leite e branco. É incoerentemente leve e chocolatudo.',26.00,1,3,'/uploads/produtos/d619097d-7612-4f86-adf3-e6ddadcf5a67.webp'),
(15,'Pão de Mel','Massa perfumada com especiarias, recheada com uma fina camada de recheio e coberta com puro chocolate ao leite. Aproximadamente 30g.',8.00,1,3,'/uploads/produtos/d612fc67-eed7-4162-98b4-462f8d7ff4e2.webp'),
(15,'Croissant de Amêndoas','Croissant tradicional passado em uma calda, recheado com uma pasta de amêndoas e assado novamente. Ao assar a pasta fica durinha e o croissant docinho e bem amanteigado. Uma "gourmandise", como dizem os franceses.',18.00,1,3,'/uploads/produtos/1c50ace3-69f1-4aa7-b40d-20f8a5d20040.webp'),
(15,'Entremet Marta Rocha (Bolo)','Uma das nossas campeãs de venda: bolo de chocolate, creme Kantine com crocante de castanha de caju, disco de suspiro, pão de ló, geleia de damasco, creme de leite fresco batido e uma casquinha fina de chocolate branco com castanhas caramelizadas.',26.00,1,3,'/uploads/produtos/72804da4-ea63-4eec-9655-2ff3e8f6ba39.webp'),
(15,'Entremet Citron (limão)','Entremet com formato de limão siciliano. Composto de mousse levinha de limão, insert (recheio) de gel cremoso de limão e cobertura de chocolate branco. É bemmmm azedinho e tem pouco açúcar. Pra quem gosta de sobremesas diferentes, ácidas e com muito contraste. Manter refrigerado.',27.00,1,3,'/uploads/produtos/a7d00437-8828-437f-826a-bd8f606d6b98.webp'),
(15,'Entremet Leo Ávila (Bolo)','Pão de ló com recheio cremoso de abacaxi e chocolate branco. Manter refrigerado.',26.00,1,3,'/uploads/produtos/8741eb3d-e78a-4106-bbba-fbe0bf1cf91a.webp'),
(15,'Entremet Leo Ávila 2.0 (Bolo)','Pão de ló com recheio cremoso de abacaxi e leite ninho. Manter refrigerado.',26.00,1,3,'/uploads/produtos/c6d0fc07-985b-4b2f-ac44-808b470c3756.webp'),
(15,'Croissant de Nutella com Morango','Croissant recheado com Nutella pura e pedaços de morangos frescos.',29.00,1,3,'/uploads/produtos/8a1c6a6c-9117-46e6-971c-4de870c05094.webp'),
(15,'Croissant Kantine','Nosso delicioso croissant recheado com creme Kantine, morangos frescos e chantilly.',30.00,1,3,''),
(15,'Croirangô','Essa sobremesa nasceu 100% de uma brincadeira na cozinha e se tornou um dos produtos mais vendidos na casa. Adaptamos o bombom de morango para o croissant. Segue o desaforo: croissant com creme Kantine e morangos frescos cobertos com ganache de chocolate.',32.00,1,3,'/uploads/produtos/8ec24047-f41c-4793-8dc3-c8467468687f.webp'),
(15,'Fatia de Chocotone Recheada','Fatia do nosso Kantitone tradicional coberta com nossos recheios. (150G)',28.00,1,3,'/uploads/produtos/ad8cdfc3-206d-427e-9d4a-1504f6dc8593.webp'),
(15,'Choux de Pistache com Nutella','Choux (massa tipo carolina) recheada com Nutella e Pistache',28.00,1,3,'/uploads/produtos/4434552a-f455-43e1-a518-c0abc4df1bc1.webp'),
(15,'Croissant com Pistache','Croissant com recheio da choux de pistache, muuuitooo boooooa!!',30.00,1,3,'/uploads/produtos/4227d297-b376-4030-bd25-6286d514a833.webp'),
(15,'Bolo de Pote Chocolatudo','Bolo de chocolate entremeado por um recheio cremoso e aveludado de chocolate. Ideal pra quem gosta das coisas mais docinhas.',20.00,1,3,'/uploads/produtos/444768b1-7702-40a5-aa56-d5509bfb7b0e.webp'),
(15,'Croissant de Pistache e Morango','Nosso croissant tradicional recheado com creme de pistache e pedaços de morango.',30.00,1,3,''),
(15,'Entremet Chocolatudo (Bolo)','Bolo de chocolate entremeado por um recheio de mousse de chocolate ao leite. Ideal pra quem gosta de mais docinho e mais intensidade! Manter refrigerado.',27.00,1,3,'/uploads/produtos/45529775-eba1-4aab-b51f-d57ad078152e.webp'),
(15,'Choux de Pistache','Choux (massa tipo carolina) recheada com nosso famoso creme de pistache.',25.00,1,3,'/uploads/produtos/875e8be6-b415-4cdb-a9fa-c3bf0c318a92.webp'),

-- LEVE, FUNCIONAL E PROTEICO
(15,'Bolo Integral de Banana (Sem açucar, sem Trigo, sem Leite)','Fatia de bolo de banana feito com mix de farinhas sem trigo, sementes de gergelim e uva passa branca. Não vai açúcar refinado nem trigo e leite.',12.00,1,3,'/uploads/produtos/263f12c9-11e5-45e9-9c37-822fc7680c35.webp'),
(15,'Brownie (LOW CARB, SEM AÇÚCAR E SEM TRIGO)','Brownie sem açúcar e sem trigo Ingredientes: chocolate sem açúcar , ovos, manteiga, xilitol e farinha de amêndoas. Produto low carb, sem açúcar, sem trigo. Contém lactose. Atenção: esse produto pode ter traços de glúten, não sendo indicados para celíacos.',17.00,1,3,'/uploads/produtos/1e401d32-cf89-4d43-844b-20df89746596.webp'),
(15,'Pote de Brownie com Morangos (LOW CARB, SEM AÇÚCAR e SEM TRIGO)','Creme de leite batido em chantilly, brownie e morangos frescos. Este produto não contém açúcar nem trigo. Produto low carb.',26.00,1,3,'/uploads/produtos/6be0ddfd-293a-47ea-9fd8-c7d5e65ecd7a.webp'),
(15,'Mousse Francesa de Chocolate ZERO','A receita preferida da Chef (mas na versão sem açúcar). Feita com chocolate Amargo (53,0% Cacau). É para quem gosta de chocolate intenso. Amantes alucinados de chocolate ao leite, fujam! kkkk',32.00,1,3,'/uploads/produtos/b5480b0b-cae9-41c3-bff0-3eecbb9ea627.webp'),
(15,'Frapê de Whey Zero','Pra galera Fit: ouvimos vocês! Fizemos uma bebida com 1 scoop de Whey, leite zero lactose, gelo e um shot de espresso. Cerca de 17g de proteína e 180 calorias.',29.00,1,4,'/uploads/produtos/8e39271b-4177-4c15-aa83-a43162c16ddf.webp'),

-- LE PETITS (Miniaturas)
(15,'Mini Baconroll','Massa folheada recheada com bacon e mel.',5.00,1,5,''),
(15,'Combo Mini Baconroll','Massa folheada recheada com bacon e mel. 4 unidades.',15.00,1,5,''),
(15,'Mini Croissant Tradicional','Versão miniatura do nosso croissant tradicional.',9.00,1,2,'/uploads/produtos/ee13f207-16f1-490e-89d8-c053521b5adb.webp'),
(15,'Mini Croissant Recheado (salgados)','Versão miniatura do nosso croissant de frango, presunto e queijo, arriel e tostado.',15.00,1,5,'/uploads/produtos/3af97f8e-7385-4a25-aa97-8337709a3b81.webp'),
(15,'Mini Croissant recheado (doces)','Versão miniatura do nosso croissant de nutella e morango, só nutella, creme kantine e croirângo.',15.00,1,3,'/uploads/produtos/c123b5c5-f405-42c9-853e-cde6c6d0926c.webp'),
(15,'Mini Croissant de Amêndoas','Versão em miniatura do croissant de amêndoas.',12.00,1,3,''),

-- CHOCOLATES E MACARONS
(15,'Brookie','Nosso primeiro carro chefe: é um brownie bem chocolatudo com pedaços de chocolate no formato de cookie! Sugerimos levá-lo ao microondas por alguns segundos antes de consumir.',16.00,1,3,'/uploads/produtos/2dbda3b3-17d1-4f3a-a13e-d097f2c0724b.webp'),
(15,'Bombom Meio Amargo com Nutella e Castanha de Caju','Bombom com chocolate meio amargo com nutella e castanhas de caju',12.00,1,8,'/uploads/produtos/643d58be-a5d2-4846-9709-e465ec362bd7.webp'),
(15,'Bombom Zero','Bombom Maciço de Chocolate meio amargo zero com amêndoas',6.00,1,8,''),
(15,'Mini Pão de Mel','Massa macia e aromática feita com mel e especiarias, recheada com delicioso doce de leite e coberta com uma generosa camada de (Chocolate Alpino)',12.00,1,3,''),
(15,'Waffer de Nutella','Pensa num biscoito crocante recheado com bastante Nutella pura e coberto por chocolate ao leite... Agora clica aí e pede porque esse trem é bom demaisssss.',18.00,1,8,'/uploads/produtos/4d886109-acda-42ad-86e3-8dc72739701c.webp'),
(15,'Bombom de Frutas Vermelhas','Bombom de frutas vermelhas.',6.00,1,8,'/uploads/produtos/0a8efbd3-4529-47de-9256-3a5fef9dedba.webp'),
(15,'Bombom Pralinê','Bombom pralinê.',6.00,1,8,'/uploads/produtos/6a030bfd-722b-4f36-9c7d-02d08cc69acf.webp'),
(15,'Waffer de Kinder','Pensa num biscoito crocante recheado com bastante creme de kinder coberto por chocolate branco... Agora clica aí e pede porque esse trem é bom demaisssss.',18.00,1,8,''),
(15,'Bombom de Caramelo Salgado','Bombom de chocolate meio amargo com recheio de caramelo salgado.',6.00,1,8,'/uploads/produtos/a3633494-c361-407c-b4d3-bd25aca83cfb.webp'),
(15,'Bombom de Chocolate (Blend de chocolate ao leite e meio amargo)','Bombom Maciço de Chocolate (blend de chocolate ao leite e meio amargo) amêndoas, castanha de caju, damasco e cranberry.',6.00,1,8,''),
(15,'Bombom de Pistache','Bombom de pistache.',6.00,1,8,'/uploads/produtos/a0a5ad72-e927-4f7c-97cb-e84db8013229.webp'),

-- BOULANGERIE & EMPÓRIO (LEVE PARA CASA)
(15,'Torta Três Chocolates 1kg','Uma das maiores queridinhas dos Kantiners: base de brownie de chocolate e mousse de chocolate meio amargo, ao leite e branco. É incoerentemente leve e chocolatudo.',180.00,1,3,'/uploads/produtos/c3918bff-8a01-45c9-a9e4-c0647b7249dd.webp'),
(15,'Croissant Tradicional Congelado','Croissant tradicional congelado para assar em casa.',10.00,1,2,'/uploads/produtos/9d79467e-a3c3-437a-a279-5266a44f7d7b.webp'),
(15,'Cappucino Zero 70g','Cappuccino zero açúcar, pacote de 70g.',32.00,1,1,'/uploads/produtos/c55dee60-ca0f-4f6a-8cc3-a36c97a8b237.webp'),
(15,'Cappucino Tradicional 100g','Cappuccino tradicional, pacote de 100g.',28.00,1,1,'/uploads/produtos/cd7bb85b-bafb-4887-8fbe-279dd0522e0d.webp'),
(15,'Chocolate Quente 70g','Chocolate quente, pacote de 70g.',32.00,1,1,'/uploads/produtos/17330cde-266f-4333-a688-6d37f7f8760b.webp'),
(15,'Café Especial Kantine - Chocolate Caramelo','Café especial com notas de Chocolate Caramelo Descrição para os apreciadores de café especial: fundo de caramelo, mel, laranja e açúcar mascavo, com doçura envolvente. Acidez tartárica leve, proporcionando uma sensação equilibrada e suave. Corpo cremoso, com finalização longa e persistente. Pontuação: 84 pontos. Contém 250g.',49.00,1,1,'/uploads/produtos/c5bac4c7-b14d-4b45-b4a8-0ee11aff2950.webp'),
(15,'Café Especial Caminho Verde','Café 100% Arábica – Região do Cerrado Mineiro Delicie-se com este café torrado cuidadosamente, que apresenta notas sensoriais de chocolate, leve toque de doce de leite, caramelo e nozes. Uma experiência rica e equilibrada, perfeita para quem aprecia os sabores autênticos do Cerrado Mineiro. Contém 250g.',45.00,1,1,'/uploads/produtos/4a3a42f1-38b0-49cf-a032-f54720a9264a.webp'),
(15,'Sorvete de Doce de Leite no Pote','Sorvete artesanal de doce de leite argentino 150ml',24.00,1,7,'/uploads/produtos/4fffbe45-9e5f-4266-b47f-3540895b2508.webp'),
(15,'Merengue de Pistache no Pote','Creme de pistache (o mesmo da choux de pistache), morangos frescos, suspiro com toque de limão e pistache triturado. Essa é uma sobremesa surpreendente e fresca, ideal para os amantes de pistache com morango.',26.00,1,3,'/uploads/produtos/4a773018-7f34-4282-b996-1de1e68fca21.webp'),
(15,'Merengue de Morango no Pote','Sobremesa bem levinha feita com morangos frescos picados, creme Kantine levinho, creme de leite fresco batido e suspiros feitos na nossa cozinha. Vem menos quantidade do que na taça. 200ml',25.00,1,3,'/uploads/produtos/ca819051-1185-4795-96bb-6cc3ee3b16f8.webp'),
(15,'Brioche Artesanal','Brioche da casa feito com ovos e manteiga. Rende aproximadamente 18 fatias (660g). Sugestão de consumo: levar no forno, na torradeira elétrica ou na frigideira e comer com manteiga, geleia ou embutidos. Pode ser usada para fazer misto quente e french toast.',45.00,1,2,'/uploads/produtos/1f5a78fe-00bd-4714-b6d9-7a24f42dc9d6.webp'),
(15,'Potinho de Suspiros','Leve, docinho e que derrete na boca! Contém aprox. 40g',17.00,1,3,'/uploads/produtos/7b2a3d7d-268e-4d51-8b7c-6f21e065dc5f.webp'),
(15,'Sablés de Natal','Pote com 150g de sablé',28.00,1,3,'/uploads/produtos/db1cc078-88cd-40e7-9297-f18c0fa573b6.webp'),
(15,'Pipoca Gourmet','Pipoca de chocolate branco com leite ninho 110g',24.00,1,3,'/uploads/produtos/7a8576d5-15fb-4b26-ba03-50dd3532d49f.webp'),

-- BEBIDAS REFRESCANTES & SHAKES
(15,'Suco de Laranja','Suco natural de laranja. Contém 300ml. (Não vai adoçado) Nosso suco de laranja é 100% natural! Por ser produzido exclusivamente com frutas frescas, seu sabor, cor e doçura podem variar naturalmente de acordo com a safra e a época do ano.',14.00,1,4,'/uploads/produtos/d577b908-c208-40c8-ae8c-67153ee0ea47.webp'),
(15,'Suco de Laranja com Morango','Suco natural de laranja com morango. Contém 300ml. (Não vai adoçado)',14.00,1,4,'/uploads/produtos/31e8ef5c-a0c1-458d-83ae-5b991b81a56b.webp'),
(15,'Suco de Morango','Suco natural de morango. Contém 300ml. (Não vai adoçado)',14.00,1,4,'/uploads/produtos/c093ad34-0559-442c-b943-f604bc2ce8f9.webp'),
(15,'Frapê de Morango','Frapê de morango feito com morangos frescos e doce na medida certa. Nossos frapês são bebidas geladas feitas à base de leite e bastante gelo.',28.00,1,4,'/uploads/produtos/5f975b27-7a74-48fd-babe-263d2217f927.webp'),
(15,'Frapê de Nutella','Frapê de Nutella (Nutella de verdade!). Decorado com Nutella pura. Nossos frapês são bebidas geladas feitas à base de leite e bastante gelo.',29.00,1,4,'/uploads/produtos/164c299c-4f57-4a2b-91d0-cf6933dd3964.webp'),
(15,'Água Mineral Com Gás','Água mineral com gás.',5.50,1,4,'/uploads/produtos/a68d6d19-6494-4626-96af-b98cde9f1229.webp'),
(15,'Água Mineral Sem Gás','Água mineral sem gás.',5.00,1,4,'/uploads/produtos/25570bd6-2aec-4013-87c1-c4a8f5a30ce6.webp'),
(15,'Refrigerantes','Escolha seu refri',8.00,1,4,'/uploads/produtos/c6f05447-ed5f-4f95-882c-d99792ed5764.webp'),

-- ADICIONAIS
(15,'Ganache','Adicional de ganache de chocolate ao leite (contém 46g)',8.00,1,NULL,''),
(15,'Geleia de Frutas Vermelhas','Adicional de geleia de frutas vermelhas (contém aproximadamente 43g)',6.00,1,NULL,'/uploads/produtos/e9370f33-89b7-46d5-8bb2-e8bc88d01a0c.webp'),
(15,'Nutella','Adicional de Nutella (contém 53g)',7.00,1,NULL,'/uploads/produtos/5b7e4097-99ed-4713-87b9-6e06119920f5.webp'),
(15,'Doce de leite','Adicional de doce de leite (contém 42g)',6.00,1,NULL,'/uploads/produtos/48c2fa64-de9d-4950-9db5-36b84d12c89a.webp'),
(15,'Creme de Pistache','Adicional de creme de pistache (contém 40g)',8.00,1,NULL,'/uploads/produtos/35aee0b7-7c9c-41c0-9a35-9adf400a4aed.webp'),
(15,'Manteiga','Adicional de manteiga (contém 20g)',4.00,1,NULL,'/uploads/produtos/f6a1d418-f373-49d5-a897-11efb92d146e.webp'),
(15,'Morango','Adicional de morango (contém aproximadamente 60g)',6.00,1,NULL,'/uploads/produtos/3530a407-2ffb-4a91-8f2c-71f0e4a84b03.webp'),
(15,'Mel','Adicional de mel (contém 25g)',5.00,1,NULL,'/uploads/produtos/3530a407-2ffb-4a91-8f2c-71f0e4a84b03.webp'),
(15,'Pesto','Adicional de tomate pesto (contém 10g)',5.00,1,NULL,''),

-- EMBALAGENS
(15,'Sacola Rosa para Presente','Sacola rosa para presente.',5.00,1,NULL,''),
(15,'Caixa para Presentear G','Caixa para presentear tamanho G.',12.00,1,NULL,''),
(15,'Caixa para Presentear P','Caixa para presentear tamanho P.',7.00,1,NULL,'/uploads/produtos/883e3141-8109-43ab-a91c-4ecfb85cad81.webp'),
(15,'Sacola Vermelha de Natal com Visor','Sacola vermelha de Natal com visor.',8.00,1,NULL,'/uploads/produtos/5e828623-f564-45e9-8870-7cfe0e5b25b2.webp'),
(15,'Sacola de Natal Cesto','Sacola de Natal em formato de cesto.',8.00,1,NULL,'/uploads/produtos/07e1683d-a91d-484d-84f8-9d658f27f43f.webp'),
(15,'Sacola Térmica para Delivery','Sacola térmica para delivery.',5.00,1,NULL,'/uploads/produtos/aa299b59-ce45-4daa-a94b-442f3cdbfb4e.webp'),

-- PARA PRESENTEAR
(15,'Cesta Experiência Kantine: Brunch Kantine','O melhor café para presentear quem você ama! Vai numa caixa Kantine com: 1 croissant da casa, 2 mini baconroll, 1 roulé à la Parisienne (brioche enrolado com presunto, cebola caramelizada e queijo gruyère), 1 waffle de pão de queijo, 1 mini baguete de longa fermentação, 1 mini geleia artesanal de frutas vermelhas, 1 mini manteiga defumada artesanal, sablé de amêndoas , 1 madeleine de limão e mel, 1 pote de iogurte grego artesanal com calda de frutas amarelas sem açúcar 1 mini granola artesanal de croissant, 1 dripcofee, 1 sachê de cappuccino Kantine, 1 suco natural de laranja, morangos frescos, 1 entremet da vitrine 1 cartãozinho com envelope.',198.00,1,NULL,'/uploads/produtos/e7e3f5a8-2e18-45ad-a4d1-88babec66849.webp'),
(15,'Cesta Bonjour','O melhor café para presentear quem você ama! A caixa Bonjour Maman é composta por 1 croissant tradicional, 1 roulé à la Parisienne (brioche enrolado com presunto, cebola caramelizada e queijo gruyère), 1 mini baconroll, 1 mini geleia artesanal de frutas vermelhas, 1 madeleine de limão e mel, 1 sablé de amêndoas , 1 suco natural de laranja, 1 drip coffee, morangos frescos e 1 cartãozinho com envelope.',108.00,1,NULL,'/uploads/produtos/af6cdad0-20c1-4519-8966-30b8aded8a08.webp'),
(15,'Cesta Le Petit','Quer enviar um mimo? Essa é uma ótima opção! Uma "lancheira" com 1 croissant tradicional, 1 mini geleia artesanal de frutas vermelhas, 1 madeleire de limão e mel, 1 drip coffee e 1 cartão com envelope.',58.00,1,NULL,'/uploads/produtos/abf215a0-201a-4077-a02a-28437e4e9e13.webp'),
(15,'Caixa Para Presentear - Clássica','Uma caixa cheia de delícias.. Contém: 2 Croissants Tradicionais 1 Geleia de Frutas Vermelhas 1 Manteiga 1 Adicional de Morango 1 Suco Natural (Laranja ou Morango) 1 Bebida de sua escolha (Cappuccino Gelado ou Chocolate Quente) 1 Entremet de Frutas Vermelhas',98.00,1,NULL,'/uploads/produtos/37ddf809-6a68-4486-84d5-ef99f5b46ff1.webp'),
(15,'Caixa para Presentear - Experiência','Uma caixa mais recheada de nossas delícias! Contém: 1 Croissant Tradicional 1 Croissant Recheado (Presunto e Queijo ou Queijo Quente) 1 Entremet da vitrine 1 Suco Natural (Laranja ou Morango) 1 Bebida da sua escolha (Cappuccinon Gelado ou Chocolate Quente) 1 Cookie Brownie 1 Manteiga 1 Geleia de Frutas Vermelhas 1 Adicional de Morango',126.00,1,NULL,'/uploads/produtos/44324406-eb2c-4826-aad3-9df920418a73.webp'),
(15,'Escrever Recado','Por favor, escreva na descrição a sua mensagem.',0.00,1,NULL,''),
(15,'Meias Kantine','Meias Kantine.',39.00,1,NULL,''),
(15,'Pelúcias','Pelúcias Kantine.',49.00,1,NULL,''),
(15,'Pote de Sablé e Café Especial','Pote com 150g de sablé Pacote com 250g de café especial',72.00,1,NULL,'');


-- =========================================================
-- PRODUTO - Le Crocant (cod_loja = 13) -> 115 produtos
-- Categorias: 1 Cafés | 2 Pães | 3 Doces | 4 Bebidas | 5 Salgados | 6 Sanduíches | 7 Sorvetes | 8 Chocolates
-- foto_url vazio (sem fotos enviadas). Banana Toast sem preço no menu: 0.00 e disponibilidade = 0.
-- =========================================================
INSERT INTO Produto (cod_loja, nome, descricao, preco, disponibilidade, cod_categoria, foto_url) VALUES
-- LANCHES
(13,'Brunch Le Crocant','3 ovos mexidos, com três fatias de bacon premium e um pão na chapa.',16.90,1,5,''),
(13,'Toast de Filé Mignon','Filé mignon, parmesão e molho de salsinha. Tempo de preparo: 25 minutos.',36.00,1,6,''),
(13,'Toast de Parma','Ovos mexidos, parma, sour cream e amêndoas laminadas. Tempo de preparo: 20 minutos.',36.00,1,6,''),
(13,'Filé Mignon ao Molho de Parmesão','Suculento filé mignon ao molho de parmesão. Tempo de preparo: 25 minutos.',38.90,1,5,''),
(13,'Misto Quente','3 fatias de pão de forma, 2 fatias de mussarela e 2 fatias de presunto.',16.50,1,6,''),
(13,'Ovos Mexidos na Chapa','3 ovos mexidos na chapa, feitos com manteiga de leite.',9.90,1,5,''),
(13,'Pão do Broto','Pão francês sem miolo, 2 fatias de mussarela e 2 fatias de presunto, na chapa.',11.90,1,6,''),
(13,'Pão do Presidente Fonseca','Inspirado em um cliente muito querido, derivado do Pão do Broto.',16.90,1,6,''),
(13,'Pão Francês com Manteiga na Chapa','Pão francês com manteiga na chapa.',3.90,1,2,''),
(13,'Pão Francês com Presunto e Muçarela na Chapa','Pão francês, com 2 fatias de presunto e 2 fatias de mussarela, na chapa.',11.90,1,6,''),
(13,'Pão Francês com Manteiga Frio','Pão francês com manteiga.',3.50,1,2,''),
(13,'3 Mini Pão de Queijo Recheado','3 pães de queijo recheados com presunto e mussarela na chapa.',11.90,1,2,''),
(13,'Pão Francês com Ovo na Chapa','Pão francês com 1 ovo, na chapa.',6.90,1,6,''),
(13,'Pão Francês com Mussarela na Chapa','Pão francês com 3 fatias de mussarela na chapa.',11.90,1,6,''),
(13,'Pão Francês com Ovo e Mussarela','Pão francês com 1 ovo e 3 fatias de mussarela, na chapa.',11.50,1,6,''),
(13,'Pão Francês com Queijo Minas na Chapa','Pão francês com duas fatias de queijo minas fresco, na chapa.',20.90,1,6,''),
(13,'Pão Francês com Peito de Peru e Queijo Minas na Chapa','Pão francês, com duas fatias de queijo minas fresco e duas fatias de peito de peru, na chapa.',22.90,1,6,''),
(13,'Pão Francês com Requeijão na Chapa','Pão francês com requeijão, na chapa.',9.90,1,6,''),
(13,'Pão Francês com Requeijão sem Chapa','Pão francês com requeijão.',5.90,1,6,''),
(13,'Pão Francês com Mortadela Defumada na Chapa','Pão francês com 3 fatias de mortadela defumada, na chapa.',8.90,1,6,''),
(13,'Pão Francês com Mortadela Ceratti na Chapa','Pão francês com 3 fatias de mortadela Ceratti, na chapa.',13.90,1,6,''),
(13,'Pão Francês com Filé Mignon, Alface e Tomate','Pão francês com filé mignon, alface e tomate. Tempo de preparo: 25 minutos.',24.90,1,6,''),
(13,'Pão Francês com Pernil, Mussarela, Alface e Tomate','Pão francês com pernil, mussarela, alface e tomate. Tempo de preparo: 25 minutos.',17.90,1,6,''),
(13,'Pão Francês com Linguiça Apimentada','Pão francês com linguiça apimentada. Atenção: linguiça apimentada. Tempo de preparo: 25 minutos.',21.90,1,6,''),
(13,'Buraco Quente','Pão francês com carne moída, milho, ervilha, tomate e mussarela.',19.90,1,6,''),
(13,'Fit Peito de Peru','Pão francês recheado com molho de maionese e mostarda, peito de peru, mussarela e tomate.',14.90,1,6,''),
(13,'Fit Patê de Frango','Pão francês recheado com patê de frango, mussarela, cenoura, alface e tomate.',14.90,1,6,''),
(13,'Fit Pão de Batata','Mini pão de batata recheado com patê de frango, cenoura e alface.',14.90,1,6,''),
(13,'Banana Toast','Pão sem miolo douradinho na chapa, recheado com doce de leite cremoso e mussarela derretida.',0.00,0,6,''),
-- SALGADOS
(13,'Mini Pizza','Mini pizza, unidade.',9.00,1,5,''),
-- PÃO DE QUEIJO, ROSCAS E BROAS
(13,'Rosquinha de Leite Ninho (unidade)','Rosquinha de leite Ninho. Valor unitário.',1.70,1,2,''),
-- CAFÉS DA CASA
(13,'Café Coado Pequeno','Café coado da casa, pequeno.',3.90,1,1,''),
(13,'Café Coado Grande','Café coado da casa, grande.',7.80,1,1,''),
-- CAFÉS ESPRESSOS
(13,'Café Espresso Tradicional','O tradicional café espresso, feito com grãos moídos na hora. 50ml.',9.90,1,1,''),
(13,'Café Espresso Curto','Café espresso tradicional, curto. 30ml.',9.90,1,1,''),
(13,'Café Espresso Duplo','Café espresso tradicional, duplo. 100ml.',15.80,1,1,''),
(13,'Café Macchiato','O tradicional café espresso terminado com crema de leite.',9.90,1,1,''),
(13,'Café Espresso Carioca','Café espresso tradicional, feito com grãos moídos na hora, ao estilo carioca.',7.90,1,1,''),
-- CAPPUCCINOS, MOKACCINOS E ACHOCOLATADOS
(13,'Cappuccino Italiano','Delicioso cappuccino italiano feito à base do café espresso com grãos moídos na hora.',11.50,1,1,''),
(13,'Nestlé Cappuccino Tradicional','Delicioso cappuccino tradicional Nestlé.',11.90,1,1,''),
(13,'Nestlé Cappuccino Alpino','Delicioso cappuccino à base de Chocolate Alpino Nestlé.',11.90,1,1,''),
(13,'Nestlé Mokaccino Dois Frades','Deliciosa bebida cremosa à base de café, leite e Chocolate Dois Frades Nestlé.',11.90,1,1,''),
(13,'Nestlé Achocolatado Nescau','Bebida quente e cremosa à base de achocolatado Nescau Nestlé.',11.90,1,4,''),
(13,'Nestlé Achocolatado Dois Frades','Bebida cremosa à base de chocolate meio amargo Dois Frades Nestlé.',11.90,1,4,''),
(13,'Nestlé Achocolatado Alpino','Bebida quente e cremosa à base de chocolate Alpino.',11.90,1,4,''),
-- CAFÉ COM LEITE
(13,'Café com Leite da Casa','Bebida à base de café coado da casa e leite integral.',7.90,1,1,''),
(13,'Café com Leite Nestlé','Bebida cremosa à base de café e leite Nestlé.',11.90,1,1,''),
-- LEITES
(13,'Leite com Toddy','Leite com Toddy.',10.00,1,4,''),
(13,'Leite Puro Frio ou Quente','Leite puro, frio ou quente.',5.90,1,4,''),
(13,'Nestlé Nescau Gelado','O verdadeiro achocolatado super gelado. Já vem adoçado.',10.00,1,4,''),
(13,'Nestlé Alpino Gelado','O marcante sabor Alpino agora na versão super gelada. Já vem adoçado.',10.00,1,4,''),
(13,'Nestlé Dois Frades Gelado','O sabor intenso do chocolate Dois Frades na versão super gelada. Já vem adoçado.',10.00,1,4,''),
-- CAFÉS GELADOS E SODAS
(13,'Frappé Cappuccino','Bebida gelada à base de cappuccino tradicional, terminada com cobertura de chantilly.',23.90,1,1,''),
(13,'Frappé Chocolate','Bebida gelada à base de leite e chocolate, terminada com cobertura de chantilly.',23.90,1,4,''),
(13,'Soda Maçã Verde','Bebida gelada feita com água gaseificada e xarope aromatizado.',18.50,1,4,''),
(13,'Frappé de Iogurte e Calda de Morango','Bebida gelada à base de iogurte com calda de morango, terminada com cobertura de chantilly.',25.90,1,4,''),
-- VITAMINAS
(13,'Vitamina Morango com Leite 400ml','Vitamina de morango com leite, 400ml.',20.00,1,4,''),
(13,'Vitamina de Banana com Leite 400ml','Vitamina de banana com leite, 400ml.',20.00,1,4,''),
(13,'Vitamina de Banana com Morango com Leite 400ml','Vitamina de banana com morango com leite, 400ml.',20.00,1,4,''),
-- ENERGÉTICOS
(13,'Monster Green 473ml','Energético não alcoólico, 473ml.',13.90,1,4,''),
-- SUCOS
(13,'Suco de Laranja 400ml','Suco de laranja, 400ml.',14.90,1,4,''),
(13,'Suco de Laranja com Acerola 400ml','Suco de laranja com acerola, à base de polpa de fruta. 400ml.',18.00,1,4,''),
(13,'Suco de Morango 400ml','Suco de morango, 400ml.',18.00,1,4,''),
(13,'Suco de Laranja com Morango 400ml','Suco de laranja com morango, 400ml.',18.00,1,4,''),
(13,'Suco de Acerola 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Abacaxi 400ml','Suco de abacaxi à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco Abacaxi com Hortelã 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Caju 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Cajá 400ml','Suco de cajá à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco de Frutas Vermelhas 400ml','Suco de morango, amora e framboesa, à base de polpa de frutas. 400ml.',18.00,1,4,''),
(13,'Suco de Maracujá 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco Mix Verde 400ml','Suco à base de polpa de fruta, com abacaxi, kiwi, maçã e hortelã. 400ml.',18.00,1,4,''),
(13,'Suco Funcional Cenoura, Beterraba e Laranja 400ml','Suco à base de polpa de fruta, 400ml.',18.00,1,4,''),
(13,'Suco Prats Laranja Integral 330ml','Suco Prats de laranja integral, 330ml.',9.90,1,4,''),
(13,'Suco Del Valle Pêssego 290ml','Suco Del Valle sabor pêssego, 290ml.',5.90,1,4,''),
(13,'Suco Del Valle Uva 290ml','Suco Del Valle sabor uva, 290ml.',5.90,1,4,''),
(13,'Del Valle Manga 290ml','Suco Del Valle sabor manga, 290ml.',5.90,1,4,''),
(13,'Kapo Del Valle Morango 200ml','Kapo Del Valle sabor morango, 200ml.',3.90,1,4,''),
(13,'Kapo Del Valle Uva 200ml','Kapo Del Valle sabor uva, 200ml.',3.90,1,4,''),
(13,'Kapo Del Valle Abacaxi 200ml','Kapo Del Valle sabor abacaxi, 200ml.',3.90,1,4,''),
(13,'Suco de Laranja Integral Pomar 300ml','Suco de laranja integral Pomar, 300ml.',7.00,1,4,''),
-- BEBIDAS LÁCTEAS
(13,'Toddynho 200ml','Toddynho, 200ml.',4.50,1,4,''),
(13,'Nescau 200ml','Nescau, 200ml.',3.90,1,4,''),
(13,'Nescau UHT Chocolate 270ml','Nescau UHT chocolate, 270ml.',8.50,1,4,''),
(13,'Nescafé Choco/Café Smoovlatte 270ml','Nescafé Choco/Café Smoovlatte, 270ml.',8.50,1,4,''),
(13,'Bebida Láctea Chocolate Alpino 280ml','Bebida láctea sabor chocolate Alpino, 280ml.',8.50,1,4,''),
(13,'Bebida Láctea Neston Vitamina 280ml','Bebida láctea Neston Vitamina, 280ml.',8.50,1,4,''),
(13,'YoPro Chocolate Danone 15g Proteína','Bebida láctea YoPro chocolate Danone, 15g de proteína.',16.90,1,4,''),
-- REFRIGERANTES
(13,'Guaraná Mineiro Baby 250ml','Guaraná Mineiro, 250ml.',2.50,1,4,''),
(13,'Guaraná Mineiro Zero 250ml','Guaraná Mineiro Zero, 250ml.',2.50,1,4,''),
(13,'Coca-Cola Original 310ml','Coca-Cola original, 310ml.',5.50,1,4,''),
(13,'Coca-Cola Zero 310ml','Coca-Cola Zero, 310ml.',5.50,1,4,''),
(13,'Sprite 310ml','Sprite, 310ml.',5.50,1,4,''),
(13,'Fanta Laranja 310ml','Fanta Laranja, 310ml.',5.50,1,4,''),
(13,'Fanta Uva 310ml','Fanta Uva, 310ml.',5.50,1,4,''),
(13,'Schweppes Citrus','Schweppes Citrus.',5.50,1,4,''),
(13,'H2OH! Limão','H2OH! sabor limão.',5.90,1,4,''),
(13,'H2OH! Limoneto 500ml','H2OH! Limoneto, 500ml.',5.90,1,4,''),
(13,'Coca-Cola Original 600ml','Coca-Cola original, 600ml.',6.50,1,4,''),
(13,'Coca-Cola Zero Açúcares 600ml','Coca-Cola Zero Açúcares, 600ml.',6.50,1,4,''),
(13,'Guaraná Mineiro 600ml','Guaraná Mineiro, 600ml.',5.50,1,4,''),
-- ÁGUAS
(13,'Água Mineral Mineiro sem Gás 500ml','Água mineral Mineiro sem gás, 500ml.',3.00,1,4,''),
(13,'Água Mineral Mineiro com Gás 500ml','Água mineral Mineiro com gás, 500ml.',3.00,1,4,''),
(13,'Água Mineral Natural Prata 510ml','Água mineral natural Prata, 510ml.',4.90,1,4,''),
(13,'Água Mineral com Gás Prata 510ml','Água mineral com gás Prata, 510ml.',4.90,1,4,''),
-- SOBREMESAS
(13,'Salada de Frutas','Salada de frutas.',11.90,1,3,''),
(13,'Pudim de Leite Condensado (unidade)','Pudim de leite condensado, unidade.',12.00,1,3,''),
(13,'Sobremesas Variadas','Consulte disponibilidade de sabores.',16.00,1,3,''),
(13,'Brownie com Sorvete de Creme','1 fatia do nosso delicioso brownie de chocolate com castanhas, acompanhado de uma refrescante bola de sorvete de creme.',25.90,1,3,''),
-- CERVEJAS
(13,'Stella Artois LN 269ml','Cerveja Stella Artois long neck, 269ml.',7.50,1,4,''),
(13,'Heineken 250ml','Cerveja Heineken, 250ml.',6.90,1,4,''),
(13,'Corona 330ml','Cerveja Corona, 330ml.',12.90,1,4,''),
(13,'Eisenbahn Pilsen 355ml','Cerveja Eisenbahn Pilsen, 355ml.',6.50,1,4,''),
(13,'Eisenbahn American IPA 355ml','Cerveja Eisenbahn American IPA, 355ml.',8.50,1,4,''),
(13,'Budweiser 330ml','Cerveja Budweiser, 330ml.',7.90,1,4,'');


-- =========================================================
-- PRODUTO - Casa Dom Farina (cod_loja = 16) -> 167 produtos
-- Categorias: 1 Cafés | 2 Pães | 3 Doces | 4 Bebidas | 5 Salgados | 6 Sanduíches | 7 Sorvetes | 8 Chocolates
-- Itens com mais de um preço (Petit/Grand, na chapa/com requeijão...) viraram um produto por opção.
-- Itens sem preço no menu ficam com preço 0.00 e disponibilidade = 0 (preencher depois).
-- =========================================================
INSERT INTO Produto (cod_loja, nome, descricao, preco, disponibilidade, cod_categoria, foto_url) VALUES
-- PETIT (acompanha Parfait da Casa, Café da Casa 150ml ou Suco de Laranja Petit 150ml)
(16,'Petit Da Casa','Sourdough tostado, ovos mexidos cremosos com queijo Emmental e bacon artesanal crocante. Com Parfait da Casa e uma bebida.',58.00,1,6,''),
(16,'Petit Paris','Croissant artesanal com presunto fino, muçarela de búfala, rúcula, tomate confit e creme Dijon. Com Parfait da Casa e uma bebida.',60.00,1,6,''),
(16,'Petit Milano','Croissant artesanal gratinado com presunto fino, blend de queijos, molho béchamel e parmesão, finalizado ao forno. Com Parfait da Casa e uma bebida.',56.00,1,6,''),
(16,'Petit Fiorentina','Toast de sourdough com creme de ricota, cogumelos frescos salteados, tomate confit, ervas frescas e parmesão. Com Parfait da Casa e uma bebida.',62.00,1,6,''),
-- DUO, PARA COMPARTILHAR
(16,'Duo da Casa','Dois sourdoughs tostados com ovos mexidos cremosos, queijo Emmental e bacon artesanal crocante. Com dois Parfaits da Casa e duas bebidas.',98.00,1,6,''),
(16,'Duo Paris','Dois croissants artesanais com presunto fino, muçarela de búfala, rúcula, tomate confit e creme Dijon. Com dois Parfaits da Casa e duas bebidas.',110.00,1,6,''),
-- ADICIONAIS
(16,'Avocado Fresco (adicional Petit)','Fatias de avocado fresco.',10.00,1,NULL,''),
-- PARFAIT
(16,'Parfait da Casa','Iogurte cremoso, granola artesanal e frutas da estação. Vegetariano.',26.00,1,3,'/uploads/produtos/92d6fe5d-7f17-4865-8e5c-7aee228db26e.jpg'),
(16,'Frutas da Estação','Seleção de frutas frescas, conforme disponibilidade. Vegetariano.',22.00,1,3,''),
-- BRUNCH & EGGS
(16,'Croque Madame','Pão brioche, presunto, queijo prato, béchamel, parmesão e ovo poché.',56.00,1,6,'/uploads/produtos/da84ce86-fb57-4ca6-9f2d-68b05583b32f.jpg'),
(16,'Croque Monsieur','Pão brioche, presunto, queijo prato, béchamel e parmesão.',50.00,1,6,'/uploads/produtos/3beb5c06-a731-4b04-b80e-e344b156d6c6.jpg'),
(16,'Pulled Pork','English muffin com costela suína prensada, queijo minas, bacon crocante e BBQ de goiabada com Jack Daniel''s Honey.',54.00,1,6,''),
(16,'Maison Pastrami (Ciabatta)','Carne bovina defumada, requeijão, rúcula, béchamel de gorgonzola e geleia de abacaxi, na ciabatta.',58.00,1,6,'/uploads/produtos/3679a1a9-a212-414a-bdd4-12ef38ffcd1f.jpg'),
(16,'Maison Pastrami (Croissant)','Carne bovina defumada, requeijão, rúcula, béchamel de gorgonzola e geleia de abacaxi, no croissant.',62.00,1,6,'/uploads/produtos/3679a1a9-a212-414a-bdd4-12ef38ffcd1f.jpg'),
(16,'Shakshuka','Tomate confit e ovo poché. Acompanha duas fatias de pão da casa. Vegetariano.',56.00,1,5,'/uploads/produtos/7af3b6d8-1ae4-460f-b328-59784bfd8449.jpg'),
(16,'Omelete Maison','Três ovos, béchamel, crispy de parma e azeite de ervas.',44.00,1,5,'/uploads/produtos/f739a022-c6f3-4c2b-889e-5784eec181a5.jpg'),
(16,'Ovos Mexidos Spéciale (Baguette)','Três ovos caipira, queijo Emmental, bacon, sal do Himalaia e pimenta-do-reino. Com baguette.',44.00,1,5,'/uploads/produtos/448de5d9-4ad2-4b3e-96d5-3cc8483487cc.jpg'),
(16,'Ovos Mexidos Spéciale (Croissant)','Três ovos caipira, queijo Emmental, bacon, sal do Himalaia e pimenta-do-reino. Com croissant.',48.00,1,5,'/uploads/produtos/448de5d9-4ad2-4b3e-96d5-3cc8483487cc.jpg'),
(16,'Benedict Petit','English muffin, ovo poché, molho hollandaise e presunto ou parma. Acompanha rúcula. Petit: um muffin e um ovo.',50.00,1,5,''),
(16,'Benedict Grand','English muffin, ovo poché, molho hollandaise e presunto ou parma. Acompanha rúcula. Grand: dois muffins e dois ovos.',58.00,1,5,''),
(16,'Benedict Gravlax Petit','English muffin, ovo poché, molho hollandaise e salmão curado da casa com dill e alcaparras. Petit: um muffin e um ovo.',62.00,1,5,''),
(16,'Benedict Gravlax Grand','English muffin, ovo poché, molho hollandaise e salmão curado da casa com dill e alcaparras. Grand: dois muffins e dois ovos.',70.00,1,5,''),
-- QUICHES (individuais, servidas mornas)
(16,'Quiche Abóbora Assada & Gorgonzola','Quiche individual servida morna. Abóbora assada, cebola agridoce e gorgonzola. Vegetariano.',22.00,1,5,''),
(16,'Quiche Frango Cremoso','Quiche individual servida morna. Frango desfiado, requeijão cremoso, salsa, cebolinha e páprica defumada.',24.00,1,5,''),
(16,'Quiche Mineiridade','Quiche individual servida morna. Carne suína de lata, queijo Canastra curado e cebola, com geleia da casa.',26.00,1,5,''),
(16,'Quiche Caprese','Quiche individual servida morna. Tomate, muçarela de búfala e pesto. Vegetariano.',26.00,1,5,''),
(16,'Quiche Brasato da Casa','Quiche individual servida morna. Carne de panela braseada no vinho tinto com requeijão cremoso.',28.00,1,5,''),
(16,'Quiche Brie Dourado','Quiche individual servida morna. Brie, cebola caramelizada no balsâmico e tomilho fresco. Vegetariano.',30.00,1,5,''),
(16,'Salada Petit (adicional à quiche)','Mix de folhas, para acompanhar a quiche.',2.00,1,5,''),
-- SANDUÍCHES FRIOS
(16,'Croissant Caprese','Croissant, creme de ricota com ervas, tomate, muçarela de búfala e pesto. Vegetariano.',46.00,1,6,''),
(16,'Carpaccio Donna (Sanduíche)','Ciabatta, carpaccio de filé-mignon, creme de queijo, alcaparras, rúcula baby e balsâmico reduzido.',62.00,1,6,''),
(16,'Salmão in Natura','Croissant, cream cheese, avocado, salmão, rúcula e molho da casa.',60.00,1,6,'/uploads/produtos/c54e26c1-e330-41e6-b074-96b56c3a09b7.jpg'),
-- CLÁSSICOS DA CASA
(16,'Bauru Maison','Pão brioche, presunto, queijo prato, tomate fresco, pasta de ervas da casa e creme Dijon.',44.00,1,6,'/uploads/produtos/0865a4c3-5990-4426-8006-a484f9c84cbf.jpg'),
(16,'Misto Artesanal','Pão brioche, presunto, queijo prato, pasta de ervas da casa e creme Dijon.',40.00,1,6,'/uploads/produtos/293d0a68-e46f-40b6-bf57-72fb5cb8f907.jpg'),
(16,'Cesta de Mini Pães de Queijo','Blend de parmesão, meia cura e Canastra, com ovos caipira. 5 unidades. Vegetariano.',22.00,1,2,'/uploads/produtos/f7b1cae8-d57e-446e-9990-09b93d8f13a1.jpg'),
-- NA CHAPA (duas fatias, com manteiga de ervas ou tradicional)
(16,'Baguette na Chapa','Duas fatias, com manteiga de ervas ou tradicional.',28.00,1,2,''),
(16,'Baguette na Chapa com Requeijão','Duas fatias, com manteiga de ervas ou tradicional, e requeijão.',34.00,1,2,''),
(16,'Brioche na Chapa','Duas fatias, com manteiga de ervas ou tradicional.',26.00,1,2,''),
(16,'Brioche na Chapa com Requeijão','Duas fatias, com manteiga de ervas ou tradicional, e requeijão.',32.00,1,2,''),
(16,'Croissant na Chapa','Croissant com manteiga de ervas ou tradicional.',30.00,1,2,''),
(16,'Croissant na Chapa com Requeijão','Croissant com manteiga de ervas ou tradicional, e requeijão.',36.00,1,2,''),
-- EXTRAS
(16,'Avocado (extra)','Fatias de avocado.',12.00,1,NULL,''),
(16,'Bacon artesanal (extra)','2 fatias.',8.00,1,NULL,''),
(16,'Ovos caipira (extra)','2 unidades.',10.00,1,NULL,''),
(16,'Queijo meia cura (extra)','2 fatias.',6.00,1,NULL,''),
(16,'Manteiga da casa ou tradicional (extra)','15 g.',8.00,1,NULL,''),
(16,'Geleia de abacaxi com pimenta (extra)','20 g.',6.00,1,NULL,''),
(16,'Geleia de frutas vermelhas (extra)','30 g.',8.00,1,NULL,''),
(16,'Mel orgânico (extra)','Mel orgânico.',6.00,1,NULL,''),
(16,'Requeijão (extra)','Requeijão.',6.00,1,NULL,''),
-- SOBREMESAS
(16,'Petit Gâteau du Chef','Chocolate belga com sorbet de maracujá, ganache de café, tuile crocante e terra de chocolate.',36.00,1,3,''),
(16,'Floresta Negra da Casa','Floresta Negra da casa.',48.00,1,3,''),
-- MENU EXPERIÊNCIA DA CASA
(16,'Menu Experiência da Casa','Salada Petit + prato principal + Petit Gâteau. Entrada (escolha uma): Jardim de Burrata ou Pera ao Sol. Principal (escolha um): Tilápia Siciliana com risoto de limão-siciliano, Ossobuco da Casa com risoto de parmesão e jus, Espaguete al Ragù ou Cabotiá Dourada (vegetariano).',98.00,1,5,''),
(16,'Menu Experiência da Casa com Coca-Cola ou suco','Menu Experiência da Casa (salada petit + prato principal + Petit Gâteau) com Coca-Cola ou suco incluso.',112.00,1,5,''),
-- SALADAS
(16,'Jardim de Burrata Petit','Burrata, tomates coloridos assados, folhas, pesto de manjericão, castanhas tostadas e redução balsâmica. Vegetariano.',28.00,1,5,''),
(16,'Jardim de Burrata Tradicional','Burrata, tomates coloridos assados, folhas, pesto de manjericão, castanhas tostadas e redução balsâmica. Vegetariano.',48.00,1,5,''),
(16,'Pera ao Sol Petit','Mix de folhas, pera caramelizada, creme de gorgonzola, nozes tostadas e molho de mostarda e mel da casa. Vegetariano.',27.00,1,5,''),
(16,'Pera ao Sol Tradicional','Mix de folhas, pera caramelizada, creme de gorgonzola, nozes tostadas e molho de mostarda e mel da casa. Vegetariano.',46.00,1,5,''),
-- MASSAS
(16,'Espaguete Ao Sugo','Espaguete fresco com molho ao sugo, manteiga, parmesão e manjericão. Vegetariano.',38.00,1,5,''),
(16,'Espaguete Ao Pesto','Espaguete fresco com pesto de manjericão, parmesão e castanhas tostadas. Vegetariano.',40.00,1,5,''),
(16,'Espaguete À Fonduta','Espaguete fresco com fonduta de parmesão, pimenta branca e pangrattato. Vegetariano.',44.00,1,5,''),
-- RISOTOS
(16,'Risoto de Parmesão','Carnaroli, manteiga, parmesão curado, pimenta branca e noz-moscada. Servido all''onda. Vegetariano.',42.00,1,5,''),
(16,'Risoto de Limão-Siciliano','Risoto de parmesão com suco e raspas de limão-siciliano e azeite verde. Servido all''onda. Vegetariano.',44.00,1,5,''),
(16,'Risoto Funghi com Filé-Mignon','Filé-mignon, cogumelos Paris e shiitake, jus de vinho, parmesão e pangrattato. Servido all''onda.',98.00,1,5,''),
(16,'Risoto Cítrico de Camarão','Camarões, bisque concentrada, tomate confit, limão-siciliano e azeite verde. Servido all''onda.',96.00,1,5,''),
-- CLÁSSICOS
(16,'Cabotiá Dourada','Tortellini de abóbora cabotiá assada, béchamel de sálvia e limão, manteiga noisette e sementes de abóbora. Vegetariano.',68.00,1,5,''),
(16,'Braseado do Cerrado','Ravioli de ossobuco braseado no vinho tinto, jus de vinho com mostarda à l''ancienne e gremolata.',78.00,1,5,''),
(16,'Espaguete al Ragù','Espaguete fresco, ragù de ossobuco, sugo, jus de vinho, parmesão e gremolata.',74.00,1,5,''),
(16,'Puttanesca Mediterrânea','Espaguete fresco, sugo, azeitonas pretas, alcaparras, anchovas, alho, pimenta calabresa e salsa.',62.00,1,5,''),
(16,'Tilápia à Siciliana','Tilápia grelhada, risoto cremoso de limão-siciliano, farofa crocante de pão artesanal e azeite verde.',74.00,1,5,''),
-- ADICIONE UMA PROTEÍNA
(16,'Adicional Mignon ao Vinho','Filé-mignon selado, jus de vinho e cebola glaceada. Para acompanhar saladas, massas e risotos.',45.00,1,5,''),
(16,'Adicional Salmão Dourado','Pele crocante, manteiga de ervas e limão. Para acompanhar saladas, massas e risotos.',49.00,1,5,''),
(16,'Adicional Camarões Verdes','Alho, manteiga cítrica e azeite verde. Para acompanhar saladas, massas e risotos.',47.00,1,5,''),
(16,'Adicional Ossobuco Prensado','Braseado no vinho, jus e cebola glaceada. Para acompanhar saladas, massas e risotos.',43.00,1,5,''),
(16,'Adicional Tilápia Siciliana','Manteiga de ervas e alcaparras. Para acompanhar saladas, massas e risotos.',35.00,1,5,''),
-- PARA COMPARTILHAR
(16,'Tábua de Frios','Salaminho hamburguês, presunto Parma e copa-lombo; brie, gouda e parmesão. Acompanha patê de tomate seco da casa, geleia artesanal, frutas da estação, uva verde assada no aceto balsâmico e pães artesanais tostados.',149.00,1,5,''),
-- APERITIVOS
(16,'Carpaccio Donna (Aperitivo)','Lâminas finas de filé-mignon, creme de parmesão, alcaparras crocantes, parmesão em lascas e rúcula baby.',77.00,1,5,''),
(16,'Burrata della Casa','Burrata, tomates confitados, pesto, castanhas, manjericão e pão de fermentação natural. Vegetariano.',54.00,1,5,''),
(16,'Arancini do Cerrado','Cinco arancini de ragù de ossobuco, servidos com aioli.',42.00,1,5,''),
(16,'Croquete de Pernil Defumado','Cinco croquetes de pernil defumado, servidos com geleia da casa.',44.00,1,5,''),
(16,'Croquete de Cabotiá & Carne-Seca','Cinco croquetes de cabotiá com carne-seca desfiada e queijo coalho, servidos com aioli de ervas.',46.00,1,5,''),
(16,'Mezzelune de Brie','Cinco mini pastéis de brie com fio de mel e tomilho. Vegetariano.',48.00,1,5,''),
-- PANINI
(16,'Panino di Filetto','Ciabatta, mignon em tiras, cebola glaceada, creme de parmesão, jus de vinho e rúcula.',57.00,1,6,''),
(16,'Panino di Salsiccia','Releitura do choripán: ciabatta, linguiça suína artesanal, pimentões, picles de cebola roxa e mostarda Dijon.',46.00,1,6,''),
(16,'Panino Canastra Dourado','Pão de fermentação natural, Canastra derretido, cebola caramelizada, geleia da casa e tomilho. Vegetariano.',44.00,1,6,''),
-- DRINKS & SPRITZ
(16,'Aperol Spritz','Aperol Spritz.',39.00,1,4,''),
(16,'Gin Tônica','Gin Tônica.',39.00,1,4,''),
(16,'Negroni','Negroni.',42.00,1,4,''),
(16,'Espresso Martini','Espresso Martini.',42.00,1,4,''),
(16,'Moscow Mule','Moscow Mule.',38.00,1,4,''),
(16,'Mojito','Mojito.',36.00,1,4,''),
(16,'Caipirinha ou Caipivodka','Sabores: maracujá com gengibre, limão taiti com manjericão ou morango.',34.00,1,4,''),
(16,'Campari','Campari.',32.00,1,4,''),
(16,'Mimosa','Mimosa.',32.00,1,4,''),
(16,'Clericô','Clericô, taça.',37.00,1,4,''),
-- PÃES DE FERMENTAÇÃO NATURAL (sem preço no menu)
(16,'Pão da Casa','Clássico de levain, miolo macio e casca crocante.',0.00,0,2,'/uploads/produtos/d0f38e3a-de3d-419d-ac88-af79e4f9d42d.jpg'),
(16,'Multigrãos','Mix de grãos, sabor profundo e textura rústica.',0.00,0,2,'/uploads/produtos/4d73d462-76f8-4c36-9d64-264efebd0225.jpg'),
(16,'Pão de Azeitonas','Longa fermentação com azeitonas selecionadas.',0.00,0,2,'/uploads/produtos/4342d834-9dbb-4eb9-994d-9663ae8cc728.jpg'),
-- CLÁSSICOS DE FORNO (sem preço no menu)
(16,'Ciabatta','Leve, aerada e com interior alveolado.',0.00,0,2,'/uploads/produtos/d34a59f0-9e6a-4ce9-a425-54d02f322da1.jpg'),
(16,'Baguette','Clássica artesanal, casca crocante e miolo leve.',0.00,0,2,'/uploads/produtos/9819acb2-ee8e-4546-988e-c2fe22cdd46b.jpg'),
(16,'Pão de Forma Multigrãos','Macio e nutritivo.',0.00,0,2,''),
(16,'Integral de Fermentação Natural','Sabor intenso e equilibrado.',0.00,0,2,'/uploads/produtos/c8653018-f66e-41ea-9999-36e9f981c119.jpg'),
(16,'Crostini de Focaccia com Ervas','Crocante e aromático.',0.00,0,2,''),
(16,'Torradas de Fermentação Natural','Feitas a partir de pães especiais.',0.00,0,2,''),
-- LINHA RESERVA (sem preço no menu)
(16,'Pão 100% Integral Reserva','Fermentação natural, sabor robusto e alta hidratação. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Damasco & Gorgonzola','Equilíbrio entre o doce e a intensidade. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Calabresa & Azeitonas','Sabor marcante com toque mediterrâneo. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Focaccia Flor de Sal & Alecrim','Macia, aromática e com azeite selecionado. Edição especial, produção limitada.',0.00,0,2,''),
(16,'Focaccia Tomate Confit & Canastra','Suculenta e intensa, com ingredientes artesanais. Edição especial, produção limitada.',0.00,0,2,''),
-- VIENNOISERIE - FOLHADOS (sem preço no menu)
(16,'Croissant','Folhado leve e crocante, com manteiga.',0.00,0,2,'/uploads/produtos/474b2385-3fa8-4527-a3d1-6ebb49aa63a9.jpg'),
(16,'Pain au Chocolat','Equilíbrio entre crocância e maciez.',0.00,0,2,'/uploads/produtos/2fe4e612-9853-4a1f-ae30-af82c004fc31.jpg'),
(16,'Cinnamon Roll','Macio, aromático e levemente especiado.',0.00,0,3,'/uploads/produtos/76cf4783-5832-4473-9211-1ca6c2fddb4b.jpg'),
(16,'Pain aux Raisins','Folhado delicado com creme e uvas-passas.',0.00,0,2,'/uploads/produtos/b2df4854-68c7-482f-b870-b53c015e673b.jpg'),
-- VIENNOISERIE - ASSINATURAS DA CASA (sem preço no menu)
(16,'Croissant de Amêndoas','Rico e delicado.',0.00,0,2,'/uploads/produtos/62139fea-efb6-48eb-99e0-fd2ea06d727d.jpg'),
(16,'Croissant Brie & Pistache','Sofisticado e equilibrado.',0.00,0,2,''),
(16,'Pain au Chocolat com Amêndoas','Intenso e crocante.',0.00,0,2,'/uploads/produtos/cf04629e-e6a5-4b77-ad14-bc9aa8bc6ed3.jpg'),
(16,'Palmier Chocolate Belga','Crocante e caramelizado.',0.00,0,3,''),
(16,'Palmier Pistache','Elegante e aromático.',0.00,0,3,''),
(16,'Cornettos','Macios e recheados com creme de avelã, pâtissière ou pistache.',0.00,0,3,'/uploads/produtos/2a098ce8-1f72-44b7-ba45-f7d2d33a1b2e.jpg'),
-- BOLOS DE ORIGEM (sem preço no menu)
(16,'Bolo de Limão Siciliano & Mirtilo','Úmido e cítrico.',0.00,0,3,''),
(16,'Carrot Cake','Aromático e macio.',0.00,0,3,''),
(16,'Bolo de Laranja & Amêndoas','Equilibrado e delicado.',0.00,0,3,''),
(16,'Bolo de Fubá com Erva-doce','Clássico brasileiro, macio e aromático.',0.00,0,3,''),
-- LINHA FORNO (sem preço no menu)
(16,'Pão de Queijo Artesanal','Clássico mineiro, macio por dentro e levemente crocante. 30g. Disponível embalado (10 unidades) ou congelado (500g e 1kg).',0.00,0,2,''),
(16,'Broinha Doce de Queijo','Delicada, levemente adocicada. 25g. Disponível embalada (10 unidades) ou congelada (500g e 1kg).',0.00,0,2,''),
-- CAFÉS - MÉTODOS E MICROLOTES
(16,'Especiais Microlote Petit (100ml)','Café especial microlote, V60 (leve e aromático) ou Clever (encorpado e intenso). 100ml.',22.00,1,1,''),
(16,'Especiais Microlote Xícara (200ml)','Café especial microlote, V60 (leve e aromático) ou Clever (encorpado e intenso). 200ml.',28.00,1,1,''),
(16,'Raridades Microlote Petit (100ml)','Café raridade microlote, V60 (leve e aromático) ou Clever (encorpado e intenso). 100ml.',26.00,1,1,''),
(16,'Raridades Microlote Xícara (200ml)','Café raridade microlote, V60 (leve e aromático) ou Clever (encorpado e intenso). 200ml.',34.00,1,1,''),
(16,'Espresso','Torra média, 30ml.',16.00,1,1,''),
(16,'Descafeinado','Extração V60, 200ml.',26.00,1,1,''),
(16,'Coado V60','Café coado no V60, 90ml.',22.00,1,1,''),
-- COM LEITE
(16,'Média Latte','Espresso com leite vaporizado e crema de leite, 200ml.',22.00,1,1,''),
(16,'Cappuccino Italiano','Clássico italiano com dois shots de espresso e pouco leite, 200ml.',24.00,1,1,''),
(16,'Cappuccino da Casa','Espresso, chocolate belga meio amargo e crema delicada, 200ml.',26.00,1,1,''),
(16,'Mocha','Espresso, chocolate belga meio amargo e crema, 200ml.',30.00,1,1,''),
(16,'Chocolate Quente','Leite vaporizado, chocolate belga meio amargo e crema de leite, 200ml.',32.00,1,1,''),
(16,'Latte Avelã','Espresso, leite vaporizado com creme de leite, creme de avelã e chantilly fresco, 280ml.',32.00,1,1,''),
-- GELADOS E CHÁS
(16,'Iced Latte','Espresso, leite integral, gelo e crema do leite, 280ml.',28.00,1,1,''),
(16,'Iced Mocha','Espresso, chocolate meio amargo, gelo e crema do leite, 280ml.',32.00,1,1,''),
(16,'Espresso Tônica','Espresso com água tônica. Sabores: tangerina ou limão-siciliano.',32.00,1,1,''),
(16,'Affogato','Affogato.',26.00,1,1,''),
(16,'Matchá','Matchá com leite vaporizado, integral ou vegetal da Nude, 280ml.',28.00,1,4,''),
(16,'Matchá Ruby','Matchá com leite vaporizado, integral ou vegetal da Nude, geleia de frutas vermelhas e gelo, 280ml.',28.00,1,4,''),
(16,'Chá Talchá','Chá Talchá. Sabores sob consulta.',28.00,1,4,''),
-- EXTRAS DO CAFÉ
(16,'Leite de aveia (extra)','Extra para o café.',6.00,1,NULL,''),
(16,'Zero lactose (extra)','Extra para o café.',6.00,1,NULL,''),
(16,'Descafeinado (extra)','Extração espresso.',4.00,1,NULL,''),
(16,'Chantilly (extra)','Extra para o café.',6.00,1,NULL,''),
(16,'Avelã (extra)','Creme de avelã, 20g.',6.00,1,NULL,''),
(16,'Leite vaporizado (extra)','Extra para o café.',6.00,1,NULL,''),
-- SEM ÁLCOOL
(16,'Água Mineral','Com ou sem gás, 330ml.',12.00,1,4,''),
(16,'Água Tônica','Tradicional ou Zero, 269ml.',12.00,1,4,''),
(16,'Coca-Cola','Tradicional ou Zero, 330ml.',10.00,1,4,''),
(16,'Suco de Laranja','Laranjas espremidas na hora, 300ml.',18.00,1,4,''),
(16,'Suco de Tangerina','Suco de tangerina, sazonal.',18.00,1,4,''),
(16,'Suco Integral de Uva','Suco integral de uva, 330ml.',14.00,1,4,''),
-- DA CASA
(16,'Pink Lemonade','Bebida rosada cítrica e refrescante, com leve toque frutado e borbulhas delicadas, 269ml.',16.00,1,4,''),
(16,'Chá Gelado Casa Madeira','Infusões naturais de chá e frutas, sem açúcar e sem conservantes, 269ml.',22.00,1,4,''),
(16,'Soda Italiana','Frutas, cítricos e água com gás. Limão-siciliano, mirtilo, tangerina ou maçã verde, 350ml.',28.00,1,4,'/uploads/produtos/99e8358d-3b73-4e02-9eb3-b1f6572cdd3c.jpg'),
(16,'Kiro','Fermentada, não alcoólica, leve e gaseificada. Sabores sob consulta, 310ml.',38.00,1,4,''),
-- VINHOS
(16,'Vinho da Casa','Tinto ou branco, taça.',42.00,1,4,''),
(16,'Espumante','Taça, 150ml.',28.00,1,4,''),
-- CERVEJAS
(16,'Chopp','Chopp, 300ml.',14.00,1,4,''),
(16,'Leopoldina','Cerveja Leopoldina, 600ml.',37.00,1,4,''),
(16,'Corona ou Corona Zero','Long neck.',16.00,1,4,''),
(16,'Michelob','Long neck.',14.00,1,4,'');
-- =========================================================
-- PRODUTO - Dona Baunilha (cod_loja = 17) -> 58 produtos
-- Categorias: 1 Cafés | 2 Pães | 3 Doces | 4 Bebidas | 5 Salgados | 6 Sanduíches | 7 Sorvetes | 8 Chocolates
-- Fotos em .webp. Itens repetidos em "Preferidos da Casa" entram uma vez só.
-- =========================================================
INSERT INTO Produto (cod_loja, nome, descricao, preco, disponibilidade, cod_categoria, foto_url) VALUES
-- PREFERIDOS DA CASA (únicos)
(17,'Fatia de Torta Banoffee','Massa crocante! Recheada com doce de leite cremoso e fatias de banana frescas, coberta com chantilly de creme de leite fresco, salpicada com canela. A queridinha da casa!',20.90,1,3,'/uploads/produtos/7dd1685d-c1cc-4668-a78e-7d22d22d1470.webp'),
(17,'Croissant Recheado de Nutella e Morangos','Croissant amanteigado, leve e saboroso, recheado com Nutella e morangos.',33.90,1,3,'/uploads/produtos/a91a12cf-3d4b-4dea-89cf-ae3ad236274e.webp'),
-- SALGADOS
(17,'Fatia de Torta de Frango - Com Catupiry','Deliciosa fatia de torta de frango cremoso com Catupiry.',24.90,1,5,'/uploads/produtos/10c39913-f081-42a8-b027-9a6890b5c67e.webp'),
(17,'Coxinha de Frango - Com Catupiry','Massa de batata sequinha, recheio generoso de frango temperado e Catupiry! Nossa campeã de vendas. 1 unidade.',14.90,1,5,'/uploads/produtos/260f0428-762a-42b2-9bcd-aee6f6d9add2.webp'),
(17,'Coxinha de Costela - Com Massa de Mandioca','Nossa receita de massa de mandioca, costela temperada e Catupiry. 1 unidade.',16.90,1,5,'/uploads/produtos/0b52e9cf-7b0a-40d9-af81-0681053e4473.webp'),
(17,'Esfirra de Carne','Massa fininha, carne de melhor qualidade, com temperos árabes. Contém tomate. 1 unidade.',14.90,1,5,'/uploads/produtos/1a8dc863-f387-445b-a18d-b9c1832e234d.webp'),
(17,'Esfirra de Carne - Com Catupiry e Bacon','Massa fininha, carne de melhor qualidade com temperos árabes, Catupiry e bacon. Contém tomate.',14.90,1,5,'/uploads/produtos/650fd265-8a18-4f4e-a04e-4ba28d4d9db4.webp'),
(17,'Misto Quente - Pão Francês com Presunto, Queijo e Requeijão','Delicioso misto quente no pão francês com presunto, queijo e requeijão.',24.90,1,6,'/uploads/produtos/c31d4d44-6418-4c96-817f-5bd0bd26b32d.webp'),
(17,'Pão de Queijo com Parmesão','Delicioso pão de queijo com parmesão ralado em volta.',9.90,1,2,'/uploads/produtos/756e3c32-02a9-4116-9a9c-9abfb85af98d.webp'),
(17,'Esfirra de Frango - Com Catupiry','Massa fininha e um incrível recheio de frango com Catupiry. Contém tomate no frango! 1 unidade.',14.90,1,5,'/uploads/produtos/e1349855-165c-4af2-b1e2-ff99f72e8fd8.webp'),
(17,'Esfirra de Peito de Peru - Com Cream Cheese e Alho Poró','Massa fininha e um incrível recheio de alho-poró, peito de peru e cream cheese.',14.90,1,5,'/uploads/produtos/a0cd58cb-3915-44ad-aada-b07da9f9440c.webp'),
(17,'Esfirra de Marguerita - Com Catupiry e Manjericão','Massa fininha e um incrível recheio de mussarela, Catupiry, manjericão e tomate. 1 unidade.',14.90,1,5,'/uploads/produtos/1a5236e6-1700-42bf-a443-e5011bba7961.webp'),
(17,'Fatia de Torta de Frango - Com Bacon e Catupiry','Deliciosa fatia de torta de frango cremoso com Catupiry e bacon.',29.77,1,5,'/uploads/produtos/f97bd175-af27-48e5-a96e-c7ebb4daaa35.webp'),
(17,'Fatia de Torta de Frango com Catupiry + Salada com Tomate Cereja','Deliciosa combinação na hora do almoço, da nossa irresistível torta de frango com Catupiry bem temperada e cremosa, acompanhado de salada fresca de rúcula, alface, tomate cereja, amêndoas laminadas e molho da casa.',40.82,1,5,'/uploads/produtos/ad378a22-c133-4b70-9f2f-fa9623babe71.webp'),
(17,'Fatia de Torta de Palmito - Com Catupiry','Deliciosa fatia de torta de palmito cremoso com Catupiry.',22.90,1,5,'/uploads/produtos/5c74e10c-d18b-4d56-94e9-eef35791bea5.webp'),
(17,'Quiche Bacon - Com Mussarela','Deliciosa quiche com um incrível recheio de mussarela e bacon.',14.90,1,5,'/uploads/produtos/43a46f83-8dca-41fd-8191-7f544c243d87.webp'),
(17,'Quiche Queijo - Com Tomate Confit','Deliciosa quiche com um incrível recheio de mussarela e tomate confit.',14.90,1,5,'/uploads/produtos/55ea0039-bbf2-453d-8b8b-daa6d562c1c3.webp'),
(17,'Quiche de Bacon ou Tomate Confit + Salada fresca','Quiche de bacon: massa quebradiça, recheada com parmesão, mussarela e bacon. Quiche de tomate: massa quebradiça, recheada de tomate confit, muito parmesão e mussarela. Acompanha deliciosa salada fresca de rúcula, alface, tomate cereja, amêndoas laminadas e molho da casa.',25.35,1,5,'/uploads/produtos/70950c44-3e4a-4a50-b074-96b56c3a09b7.webp'),
(17,'Pão Francês - Com Manteiga na Chapa','Simples e delicioso, nosso pãozinho francês com manteiga na chapa.',11.70,1,2,'/uploads/produtos/3676595d-2da1-4b33-b258-2e65cee53127.webp'),
(17,'Pão na Chapa com Crosta de Catupiry','Delicioso pão francês com crostinha de Catupiry. 1 unidade, 2 metades.',28.47,1,2,'/uploads/produtos/8f3681df-71c0-4335-8f57-7d60b9afddaf.webp'),
(17,'Croissant com Manteiga','Delicioso croissant com massa folhada, acompanha manteiga artesanal.',20.90,1,2,'/uploads/produtos/46863856-2032-4e6e-b0bf-63bd794f187b.webp'),
(17,'Croissant de Frango com Catupiry - Com Rúcula e Tomate Confit','Massa folhada recheada com Catupiry, frango temperado, mussarela, rúcula e tomates confit.',41.90,1,5,'/uploads/produtos/eca66386-8c18-4c52-a839-cd5725a57e74.webp'),
(17,'Toast Guacamole','Pão de fermentação natural, guacamole, ovo frito com gema mole e bacon frito.',44.90,1,6,'/uploads/produtos/b651723a-f70a-41a6-978d-0a2fa899d8c4.webp'),
(17,'Toast de Frango','Pão de fermentação, frango molhadinho, queijo maçaricado e tomatinhos cereja.',39.90,1,6,'/uploads/produtos/0a5a8ac3-0f4e-4aa0-a39a-53db823ec549.webp'),
(17,'Croissant Costela','Croissant recheado com costela, queijo serra da canastra e cebola crispy.',52.90,1,5,'/uploads/produtos/12e4ecbe-8862-4c29-a38b-b8487ca238a2.webp'),
-- TORTAS, COOKIES & SOBREMESAS
(17,'Cookie de Nutella - Com Massa de Baunilha','Massa de baunilha, recheado de Nutella e deliciosas gotas de chocolate.',25.90,1,3,'/uploads/produtos/30e3c8e8-c3cc-4048-8ffe-fea6047bb56c.webp'),
(17,'Torta Tiramissu (+18) - Creme Mascarponi, Licor de cacau e Café','Creme mascarponi, bolacha champanhe, banhada no vinho do porto, licor de cacau e café, salpicado com cacau 100% belga, para os amantes de café. Não indicamos o consumo para menores de 18 anos por conter licor e vinho.',24.90,1,3,'/uploads/produtos/6f7f9e47-1cf9-403e-bd78-4d58cd8f3d73.webp'),
(17,'Brownie Molhadinho - Com Nutella e Morango','Receita exclusiva da casa. Molhadinho na medida certa, com casquinha fininha e crocante por fora e muitos pedaços de chocolate. Com Nutella e morango. 1 unidade.',16.90,1,3,'/uploads/produtos/5019df77-818e-41ae-ae5a-bb98338fc0e0.webp'),
(17,'Torta Holandesa - Com Chocolate e Splits Callebaut','Massinha crocante com um creme surpresa da chefe, com pedacinhos de chocolate e splits Callebaut! 1 unidade.',16.90,1,3,'/uploads/produtos/f08a8b02-a5db-4262-8556-e2ee7c9abc53.webp'),
(17,'Torta Chocolá - Fatia Com Chocolate Belga Meio Amargo','Torta trufada elaborada com chocolate belga, para amantes de chocolate meio amargo.',29.90,1,3,'/uploads/produtos/e9631ea8-57c4-4045-9e46-57d2332f39bc.webp'),
(17,'Torta de Limão - Com Merengue Italiano','Massa crocante, com recheio de mousseline de limão azedinho no ponto certo, coberto com merengue italiano torradinho!',16.90,1,3,'/uploads/produtos/10322d7a-467c-4aca-9b36-d4a02313ce27.webp'),
(17,'Cookie Red Velvet - Com Chocolate Branco','Massa de baunilha, recheada com chocolate branco e deliciosas gotas de chocolate branco.',24.90,1,3,'/uploads/produtos/19f12c8a-e7ed-4c1f-adf0-93ee2f8c2253.webp'),
(17,'Palha Italiana - Com Brigadeiro Belga e Cacau','Brigadeiro belga e biscoito triturado moldados em tabletes polvilhado com cacau.',15.90,1,3,'/uploads/produtos/b339e4d7-8427-4bbc-83cc-7fd83a5c563f.webp'),
(17,'Waffle de Brigadeiro Belga e Morangos','Massa de waffle, crocante por fora e macia por dentro, coberta por brigadeiro belga e morangos frescos.',37.90,1,3,'/uploads/produtos/034abfc3-b38e-43f3-9c21-7575b801432a.webp'),
(17,'Waffle de Brigadeiro Branco, Banana e Nutella','Massa de waffle crocante, coberta por um delicioso brigadeiro de leite condensado cremoso, bananas e Nutella.',33.90,1,3,'/uploads/produtos/45859c18-ddce-4680-81cc-07fe8cd243b2.webp'),
(17,'Mil Folhas de Morango','Massa folhada, recheada com brigadeiro de leite condensado cremoso e morangos frescos, finalizado salpicado com açúcar de confeiteiro.',28.90,1,3,'/uploads/produtos/067c3b05-9fe1-486c-8449-d78ea3f440dd.webp'),
(17,'Mil Folhas de Chocolate e Morango','Massa folhada, recheada com ganache de chocolate meio amargo, morangos frescos e salpicado com açúcar de confeiteiro.',28.90,1,3,'/uploads/produtos/5d13c42e-0312-4be6-98fb-dc16c1941450.webp'),
(17,'Saint Honoré','Doce francês, feito com massa folhada, carolinas recheadas com creme pâtissière aveludado coberto com caramelo crocante, e merengue italiano.',25.90,1,3,'/uploads/produtos/fb6454ab-98ee-4c19-a98f-9af60e7d2119.webp'),
(17,'Éclair de Musse de Chocolate','Éclair conhecida pela explosão na boca, vem com massa pâte à choux, recheio de mousse de chocolate especial, finalizada no chocolate.',20.90,1,3,'/uploads/produtos/112616c5-5b0b-4328-9679-d20687944a18.webp'),
-- BOLOS
(17,'Bolo Mini-Vulcão de Chocolate - Com Brigadeiro de Leite Ninho','Bolo de chocolate, recheado com brigadeiro belga e uma deliciosa cobertura de brigadeiro de leite Ninho cremoso.',18.90,1,3,'/uploads/produtos/064d81a3-b998-4e5e-a192-74890b82128a.webp'),
(17,'Bolo Mini-Vulcão de Cenoura - Com Brigadeiro Belga','Essa combinação perfeita de bolo de cenoura macio com uma deliciosa cobertura e recheio do nosso irresistível brigadeiro belga!',18.90,1,3,'/uploads/produtos/dd6c82b4-ca69-4aca-9058-f635f1a79bbe.webp'),
(17,'Fatia de Bolo Ninhotella - Com Ganache de Chocolate','Fatia generosa de massa de chocolate fofinha e molhadinha, recheada com uma camada de mousse de Ninho e outra camada de um cremoso brigadeiro gourmet de Nutella, coberto com uma ganache de chocolate nobre incrivelmente aveludada!',36.90,1,3,'/uploads/produtos/95ecac49-ab38-4041-9dfe-247c033e203c.webp'),
(17,'Fatia de Bolo de Leite Ninho - Com Abacaxi e Canela','Generosa fatia de massa fofinha e molhadinha com um delicioso recheio de abacaxi cozido com canela em pau, além do sabor único de Leite Ninho. 1 unidade. Atenção: contém canela.',34.90,1,3,'/uploads/produtos/f6b78382-7c0f-4ac0-8ac3-c74f135f4f06.webp'),
-- BOLOS E SOBREMESAS GRANDES
(17,'Torta Holandesa G - Serve até 12 Pessoas','Massa de biscoito assada, com creme da casa, coberta com uma especial ganache e splits. Peso: aproximadamente 1,100kg. Serve até 12 pessoas.',189.90,1,3,'/uploads/produtos/27aab24c-5685-427c-b4b9-5499b0b6f289.webp'),
-- BEBIDAS: SUCOS & REFRIGERANTES
(17,'Coca-Cola Original 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/257aa8ff-9a3d-4dfb-84a0-9d381531023d.webp'),
(17,'Coca-Cola sem Açúcar 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/b512570f-98b7-4a54-8b7d-2f95551b339f.webp'),
(17,'Suco Natural de Laranja','Suco natural de laranja, 440ml.',15.90,1,4,'/uploads/produtos/078d93af-afe5-49e8-a7aa-dcc13001029c.webp'),
(17,'Suco Natural de Laranja com Morango','Suco natural de laranja com morango, 440ml.',19.90,1,4,'/uploads/produtos/bc6fdff0-3a36-4347-b65d-8680532cd033.webp'),
(17,'Cappuccino Quente Cremoso','Cappuccino quentinho, 200ml. Bebida já adoçada. 1 unidade.',19.90,1,1,'/uploads/produtos/afd96973-1ca7-4e36-b90e-088930cf64c3.webp'),
(17,'Sprite Original 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/c30d30e8-2872-462f-b1df-6408cd6297f1.webp'),
(17,'Sprite Zero 350ml','Lata 350ml.',11.05,1,4,'/uploads/produtos/c14b153f-aa13-45ff-8a6b-c4b1dd4caf6c.webp'),
(17,'Água com Gás','Água mineral com gás.',7.90,1,4,''),
(17,'H2O Limoneto','H2O sabor limoneto.',8.90,1,4,''),
(17,'Limonada de Coco','Bebida refrescante que combina limão e leite de coco em um sabor leve e tropical.',18.00,1,4,'/uploads/produtos/7ee0c2a5-c1e1-4a72-8cd8-12bee4e46069.webp'),
(17,'H2O Limão','H2O sabor limão.',8.90,1,4,''),
(17,'Orange Coffee','Bebida refrescante que combina suco de laranja e café expresso em um sabor cítrico e marcante.',19.90,1,1,'/uploads/produtos/262d12fc-d8fa-488b-9a64-5fb19cbcfb6a.webp'),
(17,'Iced Latte','Leite bem gelado com uma dose de café expresso e muito gelo.',22.90,1,1,'/uploads/produtos/0d8931c9-314a-4e06-8057-c0afbd98978e.webp'),
(17,'Sodas Italianas','Sabores: Frutas Vermelhas, Maçã Verde ou Limão Siciliano.',18.00,1,4,'/uploads/produtos/2a78bf23-d5d1-45d4-b3d3-64ba31dac53e.webp');


-- =========================================================
-- PRODUTO - Bistrô Gatô (cod_loja = 14) -> 78 produtos
-- Categorias: 1 Cafés | 2 Pães | 3 Doces | 4 Bebidas | 5 Salgados | 6 Sanduíches | 7 Sorvetes | 8 Chocolates
-- Itens com preço R$ 0,00 (evento/promo grátis) ficam com disponibilidade = 0
-- =========================================================
INSERT INTO Produto (cod_loja, nome, descricao, preco, disponibilidade, cod_categoria, foto_url) VALUES
-- VEREDAS DO CERRADO (EDIÇÃO ESPECIAL)
(14,'Capricho da Roça','Pão de Lurdes na chapa com manteiga de leite, queijo minas meia cura, cupim desfiado, geleia de cebola e vinho. Cebolinha para finalizar',25.00,1,6,'/uploads/produtos/7aaf0e46-b80e-40f7-a401-c343a284b25d.jpg'),
(14,'Roceiro do Cerrado','Pão de Lurdes na chapa com manteiga, queijo minas meia cura maçaricado, finalizado com mel.',19.00,1,6,'/uploads/produtos/d921e56c-352a-4082-a775-9b772d439269.jpg'),
(14,'Roceiro de Minas','Pão de Lurdes na chapa com manteiga. Acompanhamentos opcionais',9.00,1,2,'/uploads/produtos/820563c4-04a2-4728-a78f-7d22d22d1470.jpg'),
(14,'Xique Xique de Minas','Pão de Lurdes, doce de leite pastoso, queijo Minas meia cura e banana. Maçaricado e polvilhado com açúcar e canela.',22.00,1,6,'/uploads/produtos/1becefd0-cb61-47a6-9fe9-5026fd49ed54.jpg'),
-- BEBIDAS QUENTES
(14,'Café Miau (Coado)','Café especial 100% arábica, com notas de chocolate e doce de leite com tons de nozes. Coado no V60, possui acidez cítrica, corpo médio e finalização média.',9.00,1,1,'/uploads/produtos/9f1236b4-2a49-45ff-9c4f-0990a803f218.jpg'),
(14,'Pingato','Café especial coado com adicional de leite vaporizado.',12.00,1,1,'/uploads/produtos/f7ec8426dd1cdf0ba11ee33f90615c83.jpg'),
(14,'Catpuccino Gatô','Cremoso, doce e de textura impecável, com um sabor único e reconfortante. Popularmente conhecido como Cappuccino Brasileiro.',16.00,1,1,'/uploads/produtos/40fa0d9b-3beb-4087-bd91-86d583898d90.jpg'),
(14,'Catpuccino Italiano','Espresso com leite vaporizado, para quem gosta de suavidade no café sem perder o sabor.',16.00,1,1,'/uploads/produtos/504dd186-f1a0-451f-96b9-8ad7c4c99ed8.jpg'),
(14,'Afogato','Uma dose de café espresso com sorvete e calda de chocolate.',18.00,1,1,'/uploads/produtos/f4f7bdf7-bc1d-4b63-b28b-5a93e3b432ea.jpg'),
(14,'Espresso Curto','Uma dose de café 100% arábica, torrado e moído na hora, com sabor intenso, corpo médio e notas de avelã.',9.90,1,1,'/uploads/produtos/08a3e99c-239b-4e5d-a7e9-edbf2a2752bc.jpg'),
(14,'Espresso Duplo','Duas doses de café 100% arábica, torrado e moído na hora, com sabor intenso, corpo médio e notas de avelã.',15.90,1,1,'/uploads/produtos/f9afb636-33cd-4189-a8f4-dda432249038.jpg'),
(14,'Espresso Longo','Uma dose mais suave de café 100% arábica, torrado e moído na hora, com mais água.',9.90,1,1,'/uploads/produtos/f9afb636-33cd-4189-a8f4-dda432249038.jpg'),
(14,'Chocolate Quente','Bebida cremosa à base de cacau estilo europeu, perfeita para saborear com calma e prazer.',16.00,1,1,'/uploads/produtos/aa302a35-6f12-475d-84dd-8520b9538620.jpg'),
(14,'Moccaccino','Uma dose de café espresso com leite vaporizado e calda de chocolate. Perfeito para quem adora a combinação de chocolate com café.',19.00,1,1,'/uploads/produtos/6ac3eb0e-4fc6-4305-a28a-1639e83314b9.jpg'),
(14,'Macchiato Caramelo','Uma dose de café espresso com leite vaporizado, xarope de caramelo salgado e calda de caramelo.',20.00,1,1,'/uploads/produtos/60610ef8-bdbb-4043-9f08-552dcd37fefc.jpg'),
(14,'Chá Twinings','Produzidos com ingredientes orgânicos, são livres de corantes ou aromatizantes artificiais. Além disso, não possuem glúten e adição de açúcar.',11.00,1,4,'/uploads/produtos/5351c20d-079e-477a-95b1-cd3ad477fd37.jpg'),
-- BEBIDAS GELADAS
(14,'Soda Italiana','Gelo, xarope e água com gás, uma bebida leve e vibrante.',12.00,1,4,'/uploads/produtos/1c876ba9-aece-4422-b7ba-428d2f60b245.jpg'),
(14,'Iced Latte Strawberry','Leite cremoso com baunilha, xarope Vora® de morango e uma dose de espresso.',23.00,1,1,'/uploads/produtos/60d5f5c6-e554-460f-b6c3-0e3c51c5f6af.jpg'),
(14,'Iced Latte','Leite cremoso, xarope Vora®, uma dose de espresso e calda de caramelo.',19.00,1,1,'/uploads/produtos/e8f81031-ba85-424b-80e8-998461b5417f.jpg'),
(14,'Café Dalgona','Bebida cremosa de leite, café solúvel, açúcar e xarope de caramelo salgado.',19.00,1,1,'/uploads/produtos/59a93259-42e8-4319-83ee-6119d0b3b1b0.jpg'),
(14,'Catpuccino Gatô Gelado','Cremoso, de textura impecável, com um sabor único e reconfortante.',18.00,1,1,'/uploads/produtos/5a606319-ed82-4e3c-a692-7aae3fb41cee.jpg'),
(14,'Frapuccino','Combinação de cappuccino, leite e gelo triturado. Bebida cremosa parecida com milk-shake.',22.00,1,1,'/uploads/produtos/d42a5f31-283c-4be2-b1fa-334c3904204b.jpg'),
(14,'Frappé de Morango','Base de baunilha, xarope de morango, leite e gelo triturado.',22.00,1,4,'/uploads/produtos/e0521024-bcb1-4c26-be4d-d5b52f321c5f.jpg'),
(14,'Espresso Tônica','Espresso curto, água tônica, rodelas de limão e gelo. Uma combinação refrescante e leve, perfeita para quem busca um sabor único.',16.00,1,1,'/uploads/produtos/ae476c13-5a9c-4c2f-8de5-88965459d440.jpg'),
(14,'Água sem Gás','Água mineral sem gás',5.00,1,4,''),
(14,'Água com Gás','Água mineral com gás',5.00,1,4,''),
(14,'Refrigerantes','Refrigerante gelado',8.00,1,4,'/uploads/produtos/fc27b7c9-8cba-4d63-8019-ebc674d645ed.jpg'),
(14,'Sucos Prats 300ml','Suco Prats, 300ml',12.00,1,4,'/uploads/produtos/51019ca9-4f0c-450f-b74d-250ffe2cff6d.jpg'),
-- TÔ DE DIETA!
(14,'Catpuccino Zero Açúcar (~145kcal)','Catpuccino sem adição de açúcar',18.00,1,1,'/uploads/produtos/e3a969e0-a3af-4243-b939-93e9021fd9f6.jpg'),
(14,'Catpuccino Proteico Gelado (~250 Kcal)','25g de whey protein, 20g de cappuccino zero açúcar, leite integral e gelo, adoçado com sucralose.',27.00,1,1,'/uploads/produtos/e27e1c55-affa-4adf-8f1d-74817ae2d89a.jpg'),
(14,'Toast de Ovos (~350kcal)','2 fatias de pão de forma tostados com 2 ovos mexidos.',18.00,1,6,'/uploads/produtos/aa2fd1b0-1c0f-4079-9ec6-cc31134e27cd.jpg'),
(14,'Ovos Mexidos (~225kcal)','2 ovos jumbo mexidos com cebolinha e 1 fio de azeite.',12.00,1,5,'/uploads/produtos/dcadca71-fc60-4c0e-aaae-f07bfe5a79d9.jpg'),
-- CROISSANTS
(14,'Croissant Mini','Dois mini croissants folhados.',17.00,1,2,'/uploads/produtos/acba0d38-3bc4-42f9-bd94-308af6ed548a.jpg'),
(14,'Croissant Tradicional','Um clássico croissant grande folhado e crocante.',22.00,1,2,'/uploads/produtos/3e1ed8c2-f3b0-4fd3-a3e6-5f62ef6d2f09.jpg'),
(14,'Croissant de Frango Desfiado','Croissant recheado com frango desfiado, requeijão e cheiro verde. Simplesmente delicioso.',35.50,1,5,'/uploads/produtos/1f328c7d-785b-41a9-8922-834a12adc03f.jpg'),
(14,'Croissant Cupim Desfiado','Croissant recheado com queijo canastra, cupim desfiado e molho pesto. Sabor irresistível.',39.50,1,5,'/uploads/produtos/02a45aac-ba21-4119-868f-1f0e2ad6cba0.jpg'),
(14,'Croissant de Tomate Confit','Croissant recheado com tomate confitado e muçarela, finalizado com molho pesto artesanal. Leve e saboroso.',35.50,1,5,'/uploads/produtos/5b46f9ef-c9a1-4545-b4e0-f8ef4e998553.jpg'),
(14,'Croissant de Parma','Croissant recheado com presunto Parma, tomate confit, cream cheese e molho pesto.',48.00,1,5,'/uploads/produtos/b47d9876-b304-4140-9170-e19d43fdd6ef.jpg'),
(14,'Pain au chocolat','Tradicional da culinária da França, do tipo viennoiserie. Consiste de massa folhada enrolada à volta de dois palitos de chocolate belga. Acompanha calda de chocolate.',30.00,1,3,'/uploads/produtos/9c4a9bc0-2917-4a79-a8f7-b4c229875a81.jpg'),
(14,'Trio de Mini Croissant Doce (Brigadeiro, Pistache e Morango com Nutella)','Trio de mini croissants doces nos sabores brigadeiro, pistache e morango com Nutella.',39.50,1,3,'/uploads/produtos/f343f842-30e9-4de8-856a-01492eb933ff.jpg'),
(14,'Croissant de Merengue','Croissant recheado com creme belga, morangos frescos, suspiros e açúcar de confeiteiro.',37.50,1,3,'/uploads/produtos/a24df419-49be-484d-823e-0dc92acbb281.jpg'),
(14,'Croissant de Morango e Nutella','Croissant recheado com Nutella e morangos frescos.',37.50,1,3,'/uploads/produtos/7e23c0e8-4756-4b7a-b440-5d51137e7476.jpg'),
-- MAIS COMIDINHAS
(14,'Croque Monsieur','Pão de forma, presunto, queijo muçarela, molho bechamel. Sabor leve e sofisticado.',22.00,1,6,'/uploads/produtos/82d19d12-eefe-4c94-a1e0-0c13deffe188.jpg'),
(14,'Croque Madame','Pão de forma, presunto, queijo muçarela, molho bechamel e ovo com gema mole. Completo e delicioso.',25.00,1,6,'/uploads/produtos/a6423885-3f37-4a0a-bfb4-89b93ae842f5.jpg'),
(14,'Croque Mademoiselle','Pão de forma, frango desfiado, queijo muçarela, finalizado com molho bechamel e queijo canastra gratinado.',28.00,1,6,'/uploads/produtos/7e0fbd61-0ab6-4879-8c41-996cd93795a7.jpg'),
(14,'Misto Quente','Pão de forma, queijo, presunto e manteiga. Simples e irresistível.',12.00,1,6,'/uploads/produtos/0ccbeae1-d451-4e89-803e-b22b5a1728cf.jpg'),
(14,'Queijo Quente','Pão de forma, queijo e manteiga. O clássico que nunca sai de moda.',10.00,1,6,'/uploads/produtos/30d121ae-bcc6-4244-a580-9f008567d78e.jpg'),
(14,'Banana Chicken','Pão de forma tostado na chapa, frango desfiado, muçarela, requeijão e banana.',23.00,1,6,'/uploads/produtos/c7e4e755-5fe0-4214-acf1-b96e2b0f605c.jpg'),
(14,'Toast de Ovos e Bacon','2 pães de forma, ovos mexidos, farofa de bacon e catupiry, finalizado com cheiro verde. Crocante e saboroso.',23.00,1,6,'/uploads/produtos/54f81f71-9d22-4612-a263-25149481d809.jpg'),
(14,'Toast de Tomate Confit','2 pães de forma, tomate confitado e queijo, acompanhado de molho pesto artesanal. Fresquinho e leve.',25.00,1,6,'/uploads/produtos/414d1818-b7ae-4a0f-a68d-5a5c64ef2044.jpg'),
(14,'Ovos Mexidos','2 ovos super cremosos com molho bechamel.',12.00,1,5,'/uploads/produtos/2e51d163-2a3b-4c07-9c2a-7f0adf0bbf42.jpg'),
(14,'Combo Gatô','2 croissants recheados com presunto e mussarela ou frango, 4 pães de queijo, molho pesto, requeijão, morangos frescos e ganache de chocolate, duas bebidas, podendo escolher entre café coado especial ou soda italiana.',95.00,1,5,'/uploads/produtos/0a2c8025-74e3-40a1-8d6e-0db4a62b30be.jpg'),
-- PARA ADOÇAR A VIDA
(14,'Bombom de Patinha','Deliciosas trufas de chocolate nobre super recheadas.',9.50,1,8,'/uploads/produtos/d46eba11-d415-4638-96cd-023a189caeba.jpg'),
(14,'Madeleines de Café e Cacau (Edição Limitada)','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados, irresistível versão com café e cacau.',19.90,1,3,'/uploads/produtos/1f1aefd4-4826-404e-86d4-a9fa9df20f66.jpg'),
(14,'Madeleines Tradicional','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados. Um clássico francês irresistível.',15.00,1,3,'/uploads/produtos/3bc9ddeb-5c3b-4fc2-a476-965191db3832.jpg'),
(14,'Cheesecake de Goiabada','Cheesecake super cremosa com goiabada, numa base crocante. Uma sobremesa doce e deliciosa, perfeita para quem ama sabores tradicionais.',17.00,1,3,'/uploads/produtos/6ef349f3-394e-4411-b619-43cb8b369c9a.jpg'),
(14,'Cheesecake de Frutas Vermelhas','Cheesecake cremosa com frutas vermelhas, numa base crocante.',17.00,1,3,'/uploads/produtos/546afbf6-09e1-487a-830a-674220f28d1b.jpg'),
(14,'Surpresa de Morango','Bombom aberto de morango com creme branco e ganache de chocolate meio amargo.',22.00,1,3,'/uploads/produtos/322bcaa1-66bc-410f-9d71-34187d143acf.jpg'),
(14,'Merengue','Camadas de creme belga, creme de nata com suspiros e morangos frescos, uma sobremesa delicada, doce e surpreendente.',22.00,1,3,'/uploads/produtos/cc47ffec-7a8f-4f8c-ac76-94cc6b154896.jpg'),
(14,'Açaí','Açaí puro na taça com aprox. 150g. Escolha os acompanhamentos de sua preferência.',12.00,1,7,'/uploads/produtos/e1ae5014-155e-4410-812a-e1c20e5e2845.jpg'),
(14,'Mini Bolo Cenoura com Chocolate','Bolinho caseiro de cenoura, acompanha calda de chocolate e granulado.',17.00,1,3,'/uploads/produtos/6abb776c-81d3-48a3-a3d9-76f0b195ee09.jpg'),
(14,'Mini Bolo Chocolatudo','Massa de chocolate, cobertura de ganache de chocolate.',19.00,1,3,'/uploads/produtos/21429a2d-9aab-4115-90ba-7820d24db9c0.jpg'),
-- EVENTO MODLOS / MODLUS (bebidas)
(14,'Catpuccino Brasileiro','Cremoso, doce e de textura impecável, com um sabor único e reconfortante. Popularmente conhecido como Cappuccino Brasileiro.',0.00,0,1,'/uploads/produtos/9e398d0c-e685-41e5-b4d0-52548cc43d48.jpg'),
-- PROMOS DA SEMANA
(14,'REFIL Café Coado (promo de quarta)','Café especial 100% arábica, com notas de chocolate e doce de leite com tons de nozes. Coado no V60, possui acidez cítrica, corpo médio e finalização média.',9.00,1,1,'/uploads/produtos/59afecf4-4a4d-4788-b3d7-46c9eb884171.jpg'),
(14,'Pães de Queijo Mini EM DOBRO (promo de quinta)','Porção com 4 unidades. Peça adicional de molho se preferir.',8.00,1,2,'/uploads/produtos/a0fcd198-4fca-4188-afb7-25c80aff0891.jpg'),
(14,'Café Coado EM DOBRO (promo de quinta)','Café especial 100% arábica, com notas de chocolate e doce de leite com tons de nozes. Coado no V60, possui acidez cítrica, corpo médio e finalização média.',9.00,1,1,'/uploads/produtos/59afecf4-4a4d-4788-b3d7-46c9eb884171.jpg'),
(14,'Madeleines EM DOBRO (promo de quinta)','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados. Um clássico francês irresistível.',15.00,1,3,'/uploads/produtos/102a139f-6554-4f39-b17b-02ff713d0179.jpg'),
(14,'Madeleines GRÁTIS na compra de um croque (promo de sexta)','Delicados bolinhos em formato de patinhas, com uma textura macia e levemente amanteigados. Um clássico francês irresistível.',0.00,0,3,'/uploads/produtos/102a139f-6554-4f39-b17b-02ff713d0179.jpg'),
-- EVENTO MODLOS - COMIDINHAS
(14,'Mini Toast Ovos','Mini Toast de ovos mexidos com farofa de bacon',0.00,0,6,'/uploads/produtos/b2d5f1ce25d1f4c1dafa670bb8fbd59f.jpg'),
(14,'Mini Toast Tomate Confit','Mini Toast de tomate confitado, queijo e molho pesto artesanal.',0.00,0,6,'/uploads/produtos/b8d8d00a-f100-4dd3-9463-39b721fbf281.jpg'),
(14,'Mini Croque Madame','Pão de forma, presunto, queijo muçarela, molho bechamel e ovo com gema mole. Completo e delicioso.',0.00,0,6,'/uploads/produtos/07cc40e5-7b13-4dda-aa38-2e1c4d8be09f.jpg'),
(14,'Mini Croissant Cupim Desfiado','Croissant recheado com queijo canastra, cupim desfiado e molho pesto. Sabor irresistível.',0.00,0,5,'/uploads/produtos/b243756e-7c61-438d-982d-cc377d98fc99.jpg'),
(14,'Mini Croissant de Frango Desfiado','Croissant recheado com frango desfiado, requeijão e cheiro verde. Simplesmente delicioso.',0.00,0,5,'/uploads/produtos/b17c8bd5-099a-4829-a93f-f55c3f5cad11.jpg'),
(14,'Mini Croissant de Parma','Croissant recheado com presunto Parma, tomate confit, cream cheese e molho pesto.',0.00,0,5,'/uploads/produtos/cf07c59d-8d49-402c-82a2-efea66aed8c9.jpg'),
-- EVENTO MODLUS - SOBREMESAS
(14,'Mini Cheesecake Doce de Leite','Mini Cheesecake de mousse de doce de leite com chocolate',0.00,0,3,'/uploads/produtos/36b1678d-b71d-4e17-9c77-026a0490597c.jpg'),
(14,'Mini Cheesecake Frutas Vermelhas','Mini Cheesecake de frutas vermelhas',0.00,0,3,'/uploads/produtos/4916d19d-70cd-407c-86ce-24855d1e5498.jpg'),
(14,'Bombom Aberto Uva','Bombom aberto de uva com creme branco e ganache de chocolate meio amargo.',0.00,0,3,'/uploads/produtos/2e651d83-a861-417d-ad47-7f6aed6ddb2f.jpg'),
(14,'Mini Folhado Merengue','Massa folhada de merengue',0.00,0,3,'/uploads/produtos/f0996c20-f8b1-422b-9015-569647e93929.jpg');






-- =========================================================
-- PEDIDO
-- valor_total = soma dos itens + valor_frete (conferido item a item)
-- Pedidos 7 a 18 são novos: parte para hoje (2026-09-22) e parte para
-- amanhã (2026-09-23), incluindo pedidos já entregues em ambas as datas.
-- =========================================================
INSERT INTO Pedido (data_pedido, valor_frete, valor_total, status, cod_comprador, cod_loja, cod_end_entrega, cod_pagamento) VALUES
('2025-01-10 09:10:00', 5.00, 27.00, 'Entregue', 1, 1, 1, 1),
('2025-01-11 12:25:00', 6.00, 21.40, 'Entregue', 2, 2, 2, 2),
('2025-01-12 18:40:00', 4.50, 9.50, 'Entregue', 3, 3, 3, 3),
('2025-01-13 10:55:00', 7.00, 22.50, 'Em andamento', 4, 3, 4, 4),
('2025-01-14 14:15:00', 5.50, 12.50, 'Cancelado', 5, 1, 5, 5),
('2025-01-15 19:00:00', 4.00, 19.00, 'Entregue', 1, 3, 1, 6),
('2026-09-22 08:30:00', 4.50, 22.00, 'Entregue',     1, 5,  1, 12), 
('2026-09-22 12:15:00', 6.00, 52.00, 'Entregue',     2, 7,  2, 13), 
('2026-09-22 15:00:00', 5.00, 22.50, 'Em preparo',   3, 9,  3, 14), 
('2026-09-22 16:40:00', 5.50, 31.90, 'Pendente',     4, 11, 4, 15), 
('2026-09-22 07:10:00', 4.00, 33.50, 'Entregue',     5, 4,  5, 16), 
('2026-09-22 18:20:00', 5.00, 33.00, 'Em andamento', 1, 8,  1, 17), 
('2026-09-23 09:00:00', 4.50, 23.50, 'Pendente',     2, 12, 2, 18), 
('2026-09-23 10:30:00', 5.00, 24.00, 'Entregue',     3, 6,  3, 19), 
('2026-09-23 11:15:00', 5.00, 31.50, 'Em preparo',   4, 1,  4, 20), 
('2026-09-23 12:00:00', 6.00, 26.00, 'Pendente',     5, 2,  5, 21), 
('2026-09-22 09:45:00', 5.00, 25.00, 'Cancelado',    1, 10, 1, 22), 
('2026-09-23 14:20:00', 4.50, 22.50, 'Entregue',     2, 3,  2, 23),
('2026-09-23 07:15:00', 5.00, 27.00, 'Entregue',     6, 1, 18, 24), -- 19
('2026-09-23 08:00:00', 4.50, 29.50, 'Entregue',     7, 1, 19, 25), -- 20
('2026-09-23 09:10:00', 5.00, 31.50, 'Em andamento', 8, 1, 20, 26), -- 21
('2026-09-23 09:40:00', 4.00, 28.50, 'Em preparo',   9, 1, 21, 27), -- 22
('2026-09-23 07:30:00', 5.50, 16.50, 'Entregue',    10, 2, 22, 28), -- 23
('2026-09-23 08:45:00', 4.00, 19.50, 'Entregue',     6, 5, 18, 29), -- 24
('2026-09-23 11:20:00', 6.00, 36.00, 'Pendente', 9, 7, 21, 30);  -- 25

-- =========================================================
-- ITEMPEDIDO
-- =========================================================
INSERT INTO ItemPedido (quantidade, preco_unitario, cod_pedido, cod_produto) VALUES
(2, 6.50, 1, 1),
(1, 9.00, 1, 2),
(3, 0.80, 2, 5),
(2, 3.50, 2, 6),
(1, 6.00, 2, 7),
(2, 2.50, 3, 8),
(1, 8.00, 4, 9),
(1, 7.50, 4, 10),
(1, 7.00, 5, 3),
(2, 7.50, 6, 10),
(2, 5.00, 7, 17),   -- Café Coado
(1, 7.50, 7, 21),   -- Suco de Laranja Natural
(2, 16.00, 8, 29),  -- X-Burguer
(1, 14.00, 8, 34),  -- Batata Frita
(1, 7.50, 9, 40),   -- Espresso Duplo
(1, 10.00, 9, 43),  -- Torta de Maçã
(4, 4.50, 10, 50),  -- Trufa de Chocolate
(3, 2.80, 10, 53),  -- Beijinho
(3, 5.50, 11, 11),  -- Pão Italiano
(2, 6.50, 11, 14),  -- Coxinha de Frango
(1, 15.00, 12, 37), -- Açaí na Tigela
(1, 13.00, 12, 39), -- Milk Shake de Morango
(2, 6.00, 13, 55),  -- Refrigerante Lata
(2, 3.50, 13, 58),  -- Água Mineral
(1, 9.00, 14, 24),  -- Bolo de Fubá com Goiabada
(2, 5.00, 14, 27),  -- Quindim
(2, 9.00, 15, 2),   -- Cappuccino
(1, 8.50, 15, 4),   -- Torta de Limão
(10, 0.80, 16, 5),  -- Pão Francês
(2, 6.00, 16, 7),   -- Croissant
(1, 8.00, 17, 45),  -- Pão de Forma Integral
(3, 4.00, 17, 48),  -- Rosquinha de Coco
(4, 2.50, 18, 8),   -- Brigadeiro
(1, 8.00, 18, 9),   -- Bolo de Chocolate
(2, 6.50, 19, 1),   -- Café Expresso
(1, 9.00, 19, 2),   -- Cappuccino
(1, 7.00, 20, 3),   -- Café com Leite
(2, 9.00, 20, 2),   -- Cappuccino
(3, 6.50, 21, 1),   -- Café Expresso
(1, 7.00, 21, 3),   -- Café com Leite
(2, 9.00, 22, 2),   -- Cappuccino
(1, 6.50, 22, 1),   -- Café Expresso
(5, 0.80, 23, 5),   -- Pão Francês
(2, 3.50, 23, 6),   -- Pão de Queijo
(1, 5.00, 24, 17),  -- Café Coado
(1, 10.50, 24, 18), -- Mocaccino
(1, 16.00, 25, 29), -- X-Burguer
(1, 14.00, 25, 34); -- Batata Frita

-- =========================================================
-- ENTREGA
-- =========================================================
INSERT INTO Entrega (distancia, data_saida, data_entrega, status, cod_pedido, cod_entregador) VALUES
(3.2, '2025-01-10 09:20:00', '2025-01-10 09:45:00', 'Concluída', 1, 1),
(5.0, '2025-01-11 12:35:00', '2025-01-11 13:05:00', 'Concluída', 2, 2),
(2.1, '2025-01-12 18:50:00', '2025-01-12 19:10:00', 'Concluída', 3, 3),
(4.4, '2025-01-13 11:05:00', NULL, 'Em rota', 4, 1),
(2.8, '2026-09-22 08:35:00', '2026-09-22 08:55:00', 'Concluída', 7, 2),
(4.1, '2026-09-22 12:20:00', '2026-09-22 12:50:00', 'Concluída', 8, 4),
(1.9, '2026-09-22 07:15:00', '2026-09-22 07:35:00', 'Concluída', 11, 5),
(3.5, '2026-09-23 10:35:00', '2026-09-23 11:00:00', 'Concluída', 14, 6),
(2.2, '2026-09-23 14:25:00', '2026-09-23 14:50:00', 'Concluída', 18, 7),
(5.3, '2026-09-22 18:25:00', NULL, 'Em rota', 12, 8),
(2.5, '2026-09-23 07:20:00', '2026-09-23 07:40:00', 'Concluída', 19, 3),
(3.0, '2026-09-23 08:05:00', '2026-09-23 08:25:00', 'Concluída', 20, 1),
(3.8, '2026-09-23 09:15:00', NULL, 'Em rota', 21, 6),
(2.0, '2026-09-23 07:35:00', '2026-09-23 07:55:00', 'Concluída', 23, 2),
(4.6, '2026-09-23 08:50:00', '2026-09-23 09:10:00', 'Concluída', 24, 4);

-- =========================================================
-- AVALIACAOENTREGADOR
-- =========================================================
INSERT INTO AvaliacaoEntregador (data, descricao, nota, horario, cod_pedido) VALUES
('2025-01-10', 'Entregador muito rápido e educado', 5, '09:50:00', 1),
('2025-01-11', 'Entrega dentro do prazo', 4, '13:10:00', 2),
('2025-01-12', 'Um pouco atrasado, mas produto intacto', 3, '19:15:00', 3),
('2026-09-22', 'Chegou rapidinho e o café ainda estava quente', 5, '09:00:00', 7),
('2026-09-22', 'Entrega ok, só atrasou uns minutinhos', 4, '12:55:00', 8),
('2026-09-22', 'Entregador super gentil', 5, '07:40:00', 11),
('2026-09-23', 'Tudo certinho', 4, '11:05:00', 14),
('2026-09-23', 'Muito rápido, chegou antes do previsto', 5, '14:55:00', 18),
('2026-09-23', 'Rápido e simpático logo cedo', 5, '07:45:00', 19),
('2026-09-23', 'Boa entrega, só achei meio corrido', 4, '08:55:00', 24);

-- =========================================================
-- AVALIACAOLOJA
-- =========================================================
INSERT INTO AvaliacaoLoja (data, descricao, nota, horario, cod_pedido) VALUES
('2025-01-10', 'Ótimo atendimento e café delicioso', 5, '10:00:00', 1),
('2025-01-11', 'Padaria muito boa, recomendo', 5, '13:20:00', 2),
('2025-01-12', 'Doces bons, mas demorou um pouco', 4, '19:25:00', 3),
('2026-09-22', 'Café delicioso da Trilho Real', 5, '09:05:00', 7),
('2026-09-22', 'Hambúrguer bom, mas veio meio frio', 4, '13:00:00', 8),
('2026-09-22', 'Pão fresquinho, recomendo demais', 5, '07:45:00', 11),
('2026-09-23', 'Doces maravilhosos, voltarei a comprar', 5, '11:10:00', 14),
('2026-09-23', 'Brigadeiro gostoso, chegou bem embalado', 4, '15:00:00', 18),
('2026-09-23', 'Cafézinho impecável logo cedo, começou bem o dia', 5, '07:45:00', 19),
('2026-09-23', 'Café coado maravilhoso, super querido', 5, '08:55:00', 24);

-- =========================================================
-- AVALIACAOPRODUTO
-- =========================================================
INSERT INTO AvaliacaoProduto (data, descricao, nota, horario, cod_produto, cod_comprador) VALUES
('2025-01-10', 'Café bem encorpado, gostei muito', 5, '10:05:00', 1, 1),
('2025-01-11', 'Pão de queijo fresquinho e saboroso', 5, '13:25:00', 6, 2),
('2025-01-12', 'Brigadeiro muito doce para o meu gosto', 3, '19:30:00', 8, 3),
('2025-01-13', 'Bolo de chocolate úmido, ficou ótimo', 4, '11:00:00', 9, 4),
('2026-09-22', 'Café bem forte, gostei bastante', 5, '09:10:00', 17, 1),
('2026-09-22', 'Bom, mas achei um pouco salgado', 4, '13:05:00', 29, 2),
('2026-09-22', 'Crocante por fora e macio por dentro', 5, '07:50:00', 11, 5),
('2026-09-23', 'Sabor de infância, muito bom', 5, '11:15:00', 24, 3),
('2026-09-23', 'Bem docinho, recomendo', 4, '15:05:00', 8, 2),
('2026-09-23', 'Excelente para começar o dia', 5, '07:50:00', 1, 6),
('2026-09-23', 'Cappuccino cremoso, adorei', 5, '08:05:00', 2, 7),
('2026-09-23', 'Muito bom, mas achei meio doce', 4, '08:55:00', 18, 6);


