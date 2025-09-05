-- ================================
-- Criação do banco de dados
-- ================================
CREATE DATABASE rytekshop;
USE rytekshop;

-- ================================
-- Tabela ENDERECO
-- Armazena informações de endereço de clientes, funcionários e fornecedores
-- ================================
CREATE TABLE ENDERECO (
    id_endereco INT AUTO_INCREMENT PRIMARY KEY, -- chave primária
    cep VARCHAR(10) NOT NULL, -- código postal
    numero VARCHAR(8) NOT NULL, -- número do endereço
    complemento VARCHAR(100) -- complemento opcional
);

-- ================================
-- Tabela CONTA
-- Armazena informações de login dos funcionários
-- ================================
CREATE TABLE CONTA (
    id_conta INT AUTO_INCREMENT PRIMARY KEY, -- chave primária
    login VARCHAR(30) NOT NULL UNIQUE, -- login único
    senha VARCHAR(255) NOT NULL, -- senha do usuário
    cargo VARCHAR(20) NOT NULL -- cargo/função do funcionário
);

-- ================================
-- Tabela CLIENTE
-- Armazena informações dos clientes
-- ================================
CREATE TABLE CLIENTE (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL, -- nome completo
    telefone VARCHAR(20), -- telefone de contato
    email VARCHAR(100), -- e-mail
    cpf VARCHAR(14) UNIQUE NOT NULL, -- CPF único
    id_endereco INT NOT NULL, -- FK para tabela ENDERECO
    FOREIGN KEY (id_endereco) REFERENCES ENDERECO(id_endereco)
);

-- ================================
-- Tabela FUNCIONARIO
-- Armazena dados dos funcionários
-- ================================
CREATE TABLE FUNCIONARIO (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL, -- nome completo
    telefone VARCHAR(20), -- telefone de contato
    email VARCHAR(100), -- e-mail
    cpf VARCHAR(14) UNIQUE NOT NULL, -- CPF único
    id_endereco INT NOT NULL, -- FK para tabela ENDERECO
    id_conta INT NOT NULL, -- FK para tabela CONTA
    FOREIGN KEY (id_endereco) REFERENCES ENDERECO(id_endereco),
    FOREIGN KEY (id_conta) REFERENCES CONTA(id_conta)
);

-- ================================
-- Tabela FORNECEDOR
-- Armazena informações de fornecedores
-- ================================
CREATE TABLE FORNECEDOR (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL, -- nome do fornecedor
    telefone VARCHAR(20), -- telefone de contato
    email VARCHAR(100), -- e-mail
    cnpj VARCHAR(18) UNIQUE NOT NULL, -- CNPJ único
    id_endereco INT NOT NULL, -- FK para endereço
    FOREIGN KEY (id_endereco) REFERENCES ENDERECO(id_endereco)
);

-- ================================
-- Tabela CATEGORIA
-- Armazena categorias de produtos
-- ================================
CREATE TABLE CATEGORIA (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(50) NOT NULL -- nome da categoria
);

-- ================================
-- Tabela ESTOQUE
-- Armazena a quantidade atual de cada produto e o mínimo desejado
-- Permite controlar quando repor itens
-- ================================
CREATE TABLE ESTOQUE (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    quantidade_produto INT NOT NULL CHECK (quantidade_produto >= 0), -- quantidade disponível em estoque
    min_produto INT NOT NULL CHECK (min_produto >= 0) -- quantidade mínima para alerta de reposição
);

-- ================================
-- Tabela PRODUTO
-- Armazena dados dos produtos vendidos
-- Possui relacionamento com fornecedor, categoria e estoque
-- ================================
CREATE TABLE PRODUTO (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL, -- nome do produto
    descricao TEXT, -- descrição detalhada do produto
    preco DECIMAL(10,2) NOT NULL CHECK (preco >= 0), -- preço unitário
    id_fornecedor INT NOT NULL, -- FK para fornecedor do produto
    id_categoria INT NOT NULL, -- FK para categoria do produto
    id_estoque INT UNIQUE NOT NULL, -- FK para estoque do produto, 1:1
    FOREIGN KEY (id_fornecedor) REFERENCES FORNECEDOR(id_fornecedor),
    FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria),
    FOREIGN KEY (id_estoque) REFERENCES ESTOQUE(id_estoque)
);

-- ================================
-- Tabela PAGAMENTO
-- Armazena informações sobre pagamentos
-- ================================
CREATE TABLE PAGAMENTO (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    tipo VARCHAR(20) NOT NULL, -- tipo de pagamento (ex: cartão, boleto)
    parcela INT DEFAULT 1 CHECK (parcela > 0), -- número de parcelas
    desconto DECIMAL(10,2) DEFAULT 0.00 CHECK (desconto >= 0) -- desconto aplicado
);

-- ================================
-- Tabela VENDA
-- Armazena informações de cada venda realizada
-- Conecta cliente, pagamento e valor total
-- ================================
CREATE TABLE VENDA (
    id_venda INT AUTO_INCREMENT PRIMARY KEY,
    data_compra DATE NOT NULL, -- data em que a venda ocorreu
    valor_total DECIMAL(10,2) NOT NULL CHECK (valor_total >= 0), -- soma de todos os produtos vendidos
    id_cliente INT NOT NULL, -- FK para cliente que realizou a compra
    id_pagamento INT NOT NULL, -- FK para forma de pagamento
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente),
    FOREIGN KEY (id_pagamento) REFERENCES PAGAMENTO(id_pagamento)
);

-- ================================
-- Tabela PRODUTO_VENDA
-- Relacionamento N:N entre produtos e vendas
-- Permite registrar a quantidade de cada produto vendido
-- ================================
CREATE TABLE PRODUTO_VENDA (
    id_produto INT NOT NULL, -- FK para produto
    id_venda INT NOT NULL, -- FK para venda
    quantidade INT NOT NULL DEFAULT 1 CHECK (quantidade > 0), -- quantidade vendida
    PRIMARY KEY (id_produto, id_venda),
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto),
    FOREIGN KEY (id_venda) REFERENCES VENDA(id_venda)
);

-- ================================
-- Tabela RELATORIO
-- Armazena relatórios gerados pelo sistema
-- Pode ser de vendas, estoque, financeiro, clientes ou geral
-- Permite rastrear quem gerou, quando e status do relatório
-- ================================
CREATE TABLE RELATORIO (
    id_relatorio INT AUTO_INCREMENT PRIMARY KEY,
    data_geracao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, -- data e hora em que o relatório foi gerado
    tipo_relatorio ENUM('VENDAS','ESTOQUE','FINANCEIRO','CLIENTE','GERAL') NOT NULL, -- categoria do relatório
    id_venda INT, -- se for relatório de venda, FK para a venda associada
    id_funcionario INT, -- funcionário que gerou o relatório
    valor_total DECIMAL(10,2) DEFAULT 0.00 CHECK (valor_total >= 0), -- valor total resumido do relatório
    qtd_total_produtos INT DEFAULT 0 CHECK (qtd_total_produtos >= 0), -- quantidade total de produtos envolvidos
    observacao VARCHAR(255), -- campo para comentários ou observações adicionais
    status ENUM('PENDENTE','GERADO','FINALIZADO') DEFAULT 'GERADO', -- status do relatório
    FOREIGN KEY (id_venda) REFERENCES VENDA(id_venda),
    FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIO(id_funcionario)
);

-- ================================
-- Tabela MOVIMENTACAO_ESTOQUE
-- Log detalhado de entradas e saídas de produtos
-- Permite auditoria e controle de perdas ou ajustes
-- ================================
CREATE TABLE MOVIMENTACAO_ESTOQUE (
    id_mov INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL, -- FK para produto movimentado
    tipo ENUM('ENTRADA','SAIDA') NOT NULL, -- tipo da movimentação
    motivo ENUM('VENDA','COMPRA','DEVOLUCAO_CLIENTE','DEVOLUCAO_FORNECEDOR','AJUSTE') NOT NULL, -- motivo da movimentação
    quantidade INT NOT NULL CHECK (quantidade > 0), -- quantidade movimentada
    data_mov TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, -- data e hora da movimentação
    observacao VARCHAR(255), -- comentários adicionais
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto)
);