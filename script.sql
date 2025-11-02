DROP TABLE IF EXISTS uso_produto_processo CASCADE;
DROP TABLE IF EXISTS parametro_teste CASCADE;
DROP TABLE IF EXISTS teste_do_jarro_completo CASCADE;
DROP TABLE IF EXISTS processo CASCADE;
DROP TABLE IF EXISTS estoque CASCADE;
DROP TABLE IF EXISTS pagamento CASCADE;
DROP TABLE IF EXISTS tarefa CASCADE;
DROP TABLE IF EXISTS aviso CASCADE;
DROP TABLE IF EXISTS documentos CASCADE;
DROP TABLE IF EXISTS admin CASCADE;
DROP TABLE IF EXISTS funcionario CASCADE;
DROP TABLE IF EXISTS endereco CASCADE;
DROP TABLE IF EXISTS produto CASCADE;
DROP TABLE IF EXISTS eta CASCADE;
DROP TABLE IF EXISTS parametros_finais_aceitaveis CASCADE;
DROP TABLE IF EXISTS plano CASCADE;
DROP TABLE IF EXISTS forma_pagamento CASCADE;
DROP TABLE IF EXISTS cargo CASCADE;
DROP TABLE IF EXISTS prioridade CASCADE;
DROP TABLE IF EXISTS tipos_parametro CASCADE;




-------------------------------------------------------------------
-------------------------------------------------------------------
----------------------------------------------------------------
--------------------------------------------------------------------
--------------------------------------------------------------------

CREATE TABLE endereco (
  id SERIAL PRIMARY KEY,
  bairro VARCHAR(40) NOT NULL,
  cep VARCHAR(12) NOT NULL,
  rua VARCHAR(50) NOT NULL,
  cidade VARCHAR(40) NOT NULL,
  estado VARCHAR(30) NOT NULL,
  numero INTEGER NOT NULL
);


CREATE TABLE eta (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(80) NOT NULL DEFAULT('ETA'),
  capacidade DECIMAL(12,4),
  telefone VARCHAR(13) UNIQUE,
  cnpj VARCHAR(19) UNIQUE,
  id_endereco INTEGER REFERENCES endereco(id) ON DELETE CASCADE
);


CREATE TABLE prioridade (
  id SERIAL PRIMARY KEY,
  nivel VARCHAR(20) NOT NULL UNIQUE
);


CREATE TABLE cargo (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(40) NOT NULL UNIQUE,
  acesso INTEGER NOT NULL CHECK(acesso IN (1, 2, 3, 4)),
  id_eta INTEGER REFERENCES ETA(id) ON DELETE CASCADE
);


CREATE TABLE forma_pagamento (
  id SERIAL PRIMARY KEY,
  tipo_pagamento VARCHAR(30)
);


CREATE TABLE plano (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(20),
  valor_mensal DECIMAL(12,2),
  descricao TEXT,
  duracao INTEGER
);


CREATE TABLE parametros_finais_aceitaveis (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(30),
  unidade_medida VARCHAR(10),
  valor_minimo DECIMAL(12,4),
  valor_maximo DECIMAL(12,4)
);


CREATE TABLE documentos (
  id SERIAL PRIMARY KEY,
  dat_geracao DATE,
  status VARCHAR(20) CHECK(status = 'Completo' or status= 'Incompleto'),
  nome_responsavel VARCHAR(255) NOT NULL,
  url VARCHAR(255)
);


CREATE TABLE produto (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(50) NOT NULL,
  tipo VARCHAR(50) NOT NULL CHECK(tipo='Coagulante' or tipo='Floculante' or tipo='Outro'),
  unidade_medida VARCHAR NOT NULL,
  concentracao DECIMAL(12,4)
);


CREATE TABLE processo (
  id SERIAL PRIMARY KEY,
  data_processo_inicial DATE,
  volume_dagua_inicio DECIMAL(12,4),
  status VARCHAR(20) CHECK(status = 'Correto' or status= 'Incorreto'),
  id_eta INTEGER REFERENCES eta(id) ON DELETE CASCADE,
  id_documentos INTEGER REFERENCES documentos(id) ON DELETE CASCADE,
  tipo_agua VARCHAR(20) CHECK(tipo_agua = 'Tratamento' or tipo_agua='Reversao')
);


CREATE TABLE teste_do_jarro_completo (
  id SERIAL PRIMARY KEY,
  hora_inicio TIME NOT NULL,
  porcentagem DECIMAL(8,4) NOT NULL,
  hora_fim TIME NOT NULL,
  responsavel VARCHAR(80) ,
  id_processo INTEGER REFERENCES processo(id) ON DELETE CASCADE 
);


CREATE TABLE parametro_teste (
  id SERIAL PRIMARY KEY,
  valor DECIMAL(12,4)NOT NULL,
  unidade_medida VARCHAR(10) NOT NULL,
  nome VARCHAR(30) NOT NULL,
  momento VARCHAR(20) CHECK(momento='Entrada' or momento='Saida'),
  id_teste_do_jarro_completo INTEGER REFERENCES teste_do_jarro_completo(id) ON DELETE CASCADE,
  id_parametro_aceitaveis INTEGER REFERENCES parametros_finais_aceitaveis(id) ON DELETE CASCADE
);


CREATE TABLE funcionario (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(80) NOT NULL,
  email VARCHAR(40) UNIQUE,
  data_admissao DATE NOT NULL,
  data_nascimento DATE NOT NULL,
  senha VARCHAR(255) NOT NULL,
  id_eta INTEGER REFERENCES eta(id) ON DELETE CASCADE,
  id_cargo INTEGER REFERENCES cargo(id) ON DELETE CASCADE
);


CREATE TABLE admin (
  id SERIAL PRIMARY KEY,
  nome VARCHAR(80) NOT NULL,
  email VARCHAR(40) NOT NULL,
  senha VARCHAR(255) NOT NULL, 
  id_eta INTEGER REFERENCES eta(id) ON DELETE CASCADE
);


CREATE TABLE estoque (
  id SERIAL PRIMARY KEY,
  quantidade INTEGER NOT NULL CHECK(quantidade>=0),
  data_validade DATE NOT NULL,
  min_possivel_estocado INTEGER,
  id_produto INTEGER NOT NULL REFERENCES produto(id) ON DELETE CASCADE,
  id_eta INTEGER NOT NULL REFERENCES eta(id) ON DELETE CASCADE
);


CREATE TABLE pagamento (
  id SERIAL PRIMARY KEY,
  data_vencimento DATE,
  data_pagamento DATE,
  valor_pago DECIMAL(12,2),
  status VARCHAR(20) NOT NULL CHECK(status='Pago' or status='Pendente' or status='Atrasado'),
  id_plano INTEGER REFERENCES plano(id) ON DELETE CASCADE,
  id_forma_pagamento INTEGER REFERENCES forma_pagamento(id) ON DELETE CASCADE,
  id_eta INTEGER REFERENCES eta(id) ON DELETE CASCADE
);


CREATE TABLE aviso (
  id SERIAL PRIMARY KEY,
  descricao VARCHAR(255) NOT NULL,
  data_ocorrencia DATE default(current_date),
  id_prioridade INTEGER NOT NULL REFERENCES prioridade(id) ON DELETE CASCADE
);


CREATE TABLE tarefa (
  id SERIAL PRIMARY KEY,
  descricao VARCHAR(255),
  data_criacao DATE default(current_date),
  data_conclusao DATE,
  situacao VARCHAR(20) NOT NULL CHECK(situacao='Pendente' or situacao='Em Andamento' or situacao='Concluida') ,
  id_funcionario INTEGER REFERENCES funcionario(id) ON DELETE CASCADE,
  id_prioridade INTEGER REFERENCES prioridade(id) ON DELETE CASCADE
);

CREATE TABLE uso_produto_processo (
  id SERIAL PRIMARY KEY,
  quantidade_usada DECIMAL(12,4) NOT NULL,
  unidade_medida VARCHAR(10) NOT NULL,
  id_processo INTEGER  NOT NULL REFERENCES processo(id) ON DELETE CASCADE,
  id_produto INTEGER  NOT NULL REFERENCES produto(id) ON DELETE CASCADE
);


SELECT * FROM eta;
SELECT * FROM prioridade;
SELECT * FROM cargo;
SELECT * FROM forma_pagamento;
SELECT * FROM plano;
SELECT * FROM parametros_finais_aceitaveis;
SELECT * FROM documentos;
SELECT * FROM produto;
SELECT * FROM processo;
SELECT * FROM teste_do_jarro_completo;
SELECT * FROM parametro_teste;
SELECT * FROM funcionario;
SELECT * FROM admin;
SELECT * FROM estoque;
SELECT * FROM pagamento;
SELECT * FROM aviso;
SELECT * FROM tarefa;
SELECT * FROM uso_produto_processo;
SELECT * FROM endereco;





---------------------------------------------
-----------------DATALOAD--------------------
---------------------------------------------
------------------------------------------------------------------------
------------------------------------------------------------------------
------------------------------------------------------------------------

INSERT INTO endereco (bairro, cep, rua, cidade, estado, numero) VALUES
('Centro', '12345678', 'Av. Principal', 'São Paulo', 'SP', 100),
('Industrial', '87654321', 'Rua das Águas', 'Campinas', 'SP', 200),
('Jardim América', '11223344', 'Rua das Flores', 'Rio de Janeiro', 'RJ', 3),
('Vila Nova', '55667788', 'Av. das Nações', 'Belo Horizonte', 'MG', 4),
('Boa Vista', '99887766', 'Rua das Palmeiras', 'Curitiba', 'PR', 5);

-- =======================
-- ETA
-- =======================
INSERT INTO eta (nome, capacidade, telefone, cnpj, id_endereco) VALUES
('ETA Central', 15000.5000, '11 957959849', 12345678000195,1),
('ETA Norte', 8000.0000, '11 957959848', 45678901000112, 2),
('ETA Sul', 12000.0000, '11 957959847', 23456789000134, 3),
('ETA Leste', 10000.0, '11 957959846', 98765432000110, 4),
('ETA Oeste', 9000.0, '11 957959845', 56789012000148, 5),
('ETA Superior', 9000.0, '11 957990837', 11111111111111, 5),
('ETA Jardim', 11000.7500, '11 957959844', 22222222000122, 4),
('ETA Vila Nova', 9500.5000, '11 957959843', 33333333000133, 3),
('ETA Parque', 13000.2500, '11 957959842', 44444444000144, 2),
('ETA Centro-Sul', 8700.0000, '11 957959841', 55555555000155, 1),
('ETA Cidade Alta', 10200.0000, '11 957959840', 66666666000166, 3);


-- =======================
-- Prioridade
-- =======================
INSERT INTO prioridade (nivel) VALUES
('Baixa'),
('Média'),
('Alta'),
('Crítica');

-- =======================
-- Cargo
-- =======================
INSERT INTO cargo (nome, acesso, id_eta) VALUES
('Operador', 1, 1),
('Técnico', 2, 2),
('Engenheiro', 3, 3),
('Gestor', 4, 4);

-- =======================
-- Forma de pagamento
-- =======================
INSERT INTO forma_pagamento (tipo_pagamento) VALUES
('Boleto'),
('Cartão de Crédito'),
('Pix');

-- =======================
-- Plano
-- =======================
INSERT INTO plano (nome, valor_mensal, descricao, duracao) VALUES
('Básico', 199.90, 'descricao', 30),
('Avançado', 399.90, 'descricao', 30),
('Premium', 699.90, 'descricao', 30);

-- =======================
-- Parâmetros finais aceitáveis
-- =======================
INSERT INTO parametros_finais_aceitaveis (nome, unidade_medida, valor_minimo, valor_maximo) VALUES
('Cloro Residual Livre', 'mg/L', 0.2000, 2.0000),
('Turbidez', 'NTU', 0.0000, 5.0000),
('pH', 'Unid. pH', 6.0000, 9.5000),
('Fluoreto', 'mg/L', 0.6000, 1.5000),
('Alcalinidade', 'mg/L', 30.0, 120.0);

-- =======================
-- Documentos
-- =======================
INSERT INTO documentos (dat_geracao, status, nome_responsavel, url) VALUES
(current_date, 'Completo', 'João Silva', 'http://docs/relatorio1.pdf'),
(current_date, 'Incompleto', 'Maria Souza', 'http://docs/relatorio2.pdf'),
(current_date, 'Incompleto', 'Carlos Oliveira', 'http://docs/relatorio3.pdf'),
(current_date, 'Incompleto', 'Fernanda Costa', 'http://docs/relatorio4.pdf'),
(current_date, 'Incompleto', 'Paulo Lima', 'http://docs/relatorio5.pdf');
-- =======================
-- Produtos
-- =======================
INSERT INTO produto (nome, tipo, unidade_medida, concentracao) VALUES
('Sulfato de Alumínio', 'Coagulante', 'mg/L', 48.5000),
('Cloro Gás', 'Coagulante', 'mg/L', 99.0000),
('Fluoreto de Sódio', 'Coagulante', 'mg/L', 90.0000),
('Permanganato de Potássio', 'Coagulante', 'mg/L', 85.0),
('Hipoclorito de Sódio', 'Coagulante', 'mg/L', 50.0);
-- =======================
-- Processos (um para cada teste do jarro)
-- =======================
INSERT INTO processo (data_processo_inicial, volume_dagua_inicio, status, id_eta, id_documentos, tipo_agua) VALUES
(current_date, 5000.0000, 'Correto', 1, 1, 'Tratamento'),
(current_date, 3000.0000, 'Correto', 2, 2, 'Reversao'),
(current_date, 5200.0000, 'Correto', 1, 1, 'Tratamento'),
(current_date, 5100.0000, 'Correto', 2, 2, 'Tratamento'),
(current_date, 4800.0000, 'Correto', 1, 1, 'Reversao');

-- =====================
-- Teste do jarro completo
-- =======================
INSERT INTO teste_do_jarro_completo (hora_inicio, porcentagem, hora_fim, responsavel, id_processo) VALUES
('08:00:00', 75.5000, '10:00:00', 'Carlos Mendes', 1),
('14:00:00', 60.0000, '15:30:00', 'Fernanda Lima', 2),
('08:00:00', 75.0, '08:45:00', 'Carlos Silva', 3),
('09:00:00', 80.0, '09:50:00', 'Mariana Souza', 4),
('10:15:00', 78.5, '11:05:00', 'João Pedro', 5);

-- =======================
-- Parâmetros de teste
-- =======================
INSERT INTO parametro_teste (valor, unidade_medida, nome,id_teste_do_jarro_completo, momento,id_parametro_aceitaveis) VALUES
-- registros já existentes
(1.2000, 'mg/L', 'Cloro Residual Livre', 1, 'Entrada', 1),
(4.5000, 'NTU', 'Turbidez', 1, 'Saida', 2),
(5.8000, 'Unid. pH', 'pH', 1, 'Saida', 3),
(2.5000, 'mg/L', 'Cloro Residual Livre', 2, 'Saida', 1),
(7.0000, 'NTU', 'Turbidez', 2, 'Saida', 2);
-- =======================
-- Funcionários
-- =======================
INSERT INTO funcionario (nome, email, data_admissao, data_nascimento, senha, id_eta, id_cargo) VALUES
('Pedro Gomes', 'pedro@eta.com', '2022-01-10', '1990-06-15', 'senha1',1, 1),
('Ana Costa', 'ana@eta.com', '2023-03-22', '1985-09-25', 'senha2',2, 3),
('Lucas Almeida', 'lucas@eta.com', '2021-11-05', '1992-02-10', 'senha3', 3, 2),
('Fernanda Lima', 'fernanda@eta.com', '2020-06-12', '1988-07-18','senha4', 4, 1),
('Rafael Sousa', 'rafael@eta.com', '2019-04-20', '1991-05-22', 'senha5', 5, 2);

-- =======================
-- Admin
-- =======================
INSERT INTO admin (nome, email, senha,id_eta) VALUES
('Administrador Central', 'admin@eta.com','senha1', 1);
INSERT INTO admin (nome, email, senha) VALUES
('AdminMaster', 'vireya@gmail.com','senha1');

-- =======================
-- Estoque
-- =======================
INSERT INTO estoque (quantidade, data_validade, min_possivel_estocado, id_produto, id_eta) VALUES
(100, '2026-01-01', 20, 1, 1),
(50, '2025-12-15', 10, 2, 2),
(80, '2025-11-20', 15, 3, 3),
(60, '2025-10-15', 10, 4, 4),
(120, '2025-12-31', 20, 5, 5);

-- =======================
-- Pagamentos
-- =======================
INSERT INTO pagamento (data_vencimento, data_pagamento, valor_pago, status, id_plano, id_forma_pagamento, id_eta) VALUES
('2025-09-10', '2025-09-04', 199.90, 'Pago', 1, 1, 1),
('2025-09-15', NULL, NULL, 'Pendente', 2, 2, 2);

-- =======================
-- Avisos
-- =======================
INSERT INTO aviso (descricao, id_prioridade) VALUES
('Manutenção preventiva no sistema de cloração', 3),
('Baixo nível de estoque de coagulante', 2),
('Troca de filtros prevista para próxima semana', 2),
('Aumento de turbidez detectado', 3),
('Parâmetro de pH fora da faixa ideal', 3),
('Documentação incompleta de processos', 1);
-- =======================
-- Tarefas
-- =======================
INSERT INTO tarefa (descricao, data_conclusao, situacao, id_funcionario, id_prioridade) VALUES
('Verificar nível de turbidez', NULL, 'Pendente', 1, 2),
('Emitir relatório de conformidade', current_date, 'Concluida', 2, 1),
('Testar cloro residual', NULL, 'Pendente', 3, 3),
('Atualizar planilha de estoque', NULL, 'Pendente', 4, 2),
('Inspecionar filtros', NULL, 'Pendente', 5, 3),
('Registrar parâmetros do teste do jarro', NULL, 'Pendente', 2, 2);
-- =======================
-- Uso de produtos em processos
-- =======================
INSERT INTO uso_produto_processo (quantidade_usada, unidade_medida, id_processo, id_produto) VALUES
(10.5000, 'mg/L', 1, 1),
(5.0000, 'mg/L', 1, 2),
(2.0000, 'mg/L', 2, 3),
(8.0, 'mg/L', 3, 4),
(6.5, 'mg/L', 4, 5);

----------------------------------------------------------------------------
----------------------------------------------------------------------------
----------------------------------------------------------------------------
----------------------------------------------------------------------------


----------------------------------------------------------------------------
------------------------------VIEW------------------------------------------
----------------------------------------------------------------------------



CREATE VIEW FuncionarioMaisNovo AS
SELECT * FROM FUNCIONARIO
ORDER BY data_admissao ASC; 

CREATE VIEW FuncionarioMaisAntigo AS
SELECT * FROM FUNCIONARIO
ORDER BY data_admissao DESC;

CREATE VIEW ProdutoComMaiorEstoque AS
SELECT p.id, p.nome, e.quantidade
FROM produto p
JOIN estoque e ON p.id = e.id_produto
ORDER BY e.quantidade DESC;

CREATE VIEW ProdutoComMenorEstoque AS
SELECT p.id, p.nome, e.quantidade
FROM produto p
JOIN estoque e ON p.id = e.id_produto
ORDER BY e.quantidade ASC;

CREATE VIEW ProdutosCoagulantes AS
SELECT * from produto where tipo = 'Coagulante';

CREATE VIEW ProdutosFloculantes AS
SELECT * from produto where tipo = 'Floculante';




