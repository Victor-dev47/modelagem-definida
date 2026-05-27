CREATE DATABASE helpdesk;
USE helpdesk;

-- =====================================================
-- TABELA EMPRESA
-- =====================================================

CREATE TABLE empresa (
    idEmpresa INT AUTO_INCREMENT PRIMARY KEY,
    CNPJ VARCHAR(18) NOT NULL UNIQUE,
    dominioEmail VARCHAR(75) NOT NULL UNIQUE,
    nome VARCHAR(255) NOT NULL,
    nomeFantasia VARCHAR(90) NOT NULL,

    tipoLogradouro VARCHAR(20) NOT NULL,
    nomeLogradouro VARCHAR(50) NOT NULL,
    bairro VARCHAR(50) NOT NULL,
    cep VARCHAR(8) NOT NULL,
    complemento VARCHAR(50),

    cidade VARCHAR(50) NOT NULL,
    estado VARCHAR(2) NOT NULL,

    telefone VARCHAR(20) NOT NULL,
    ddd VARCHAR(3) NOT NULL,
    ddi VARCHAR(3) NOT NULL,

    plano ENUM('Mensal', 'Anual') NOT NULL

) ENGINE=InnoDB;


-- =====================================================
-- TABELA USUARIO
-- =====================================================

CREATE TABLE usuario (
    idUsuario INT AUTO_INCREMENT PRIMARY KEY,
    idEmpresa INT NOT NULL,

    nome VARCHAR(85) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    login VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,

    cargo VARCHAR(55),
    setor VARCHAR(55),

    tipoUsuario ENUM(
        'Administrador',
        'Tecnico',
        'Cliente'
    ) NOT NULL,

    especialidade VARCHAR(155),

    ativo BOOLEAN DEFAULT TRUE,

    dataCriacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_usuario_empresa
        FOREIGN KEY (idEmpresa)
        REFERENCES empresa(idEmpresa)
        ON DELETE CASCADE

) ENGINE=InnoDB;


-- =====================================================
-- TABELA SLA
-- =====================================================

CREATE TABLE sla (
    idSLA INT AUTO_INCREMENT PRIMARY KEY,

    nomeSLA VARCHAR(75) NOT NULL,

    tempoRespostaMinutos INT NOT NULL,
    tempoResolucaoMinutos INT NOT NULL,

    descricao TEXT NOT NULL

) ENGINE=InnoDB;


-- =====================================================
-- TABELA CATEGORIA
-- =====================================================

CREATE TABLE categoria (
    idCategoria INT AUTO_INCREMENT PRIMARY KEY,

    nomeCategoria VARCHAR(55) NOT NULL,

    descricao TEXT NOT NULL

) ENGINE=InnoDB;


-- =====================================================
-- TABELA TICKET
-- =====================================================

CREATE TABLE ticket (
    idTicket INT AUTO_INCREMENT PRIMARY KEY,

    idUsuario INT NOT NULL,
    idTecnico INT,
    idCategoria INT NOT NULL,
    idSLA INT NOT NULL,

    titulo VARCHAR(75) NOT NULL,
    descricao TEXT NOT NULL,

    statusTicket ENUM(
        'Aberto',
        'Em andamento',
        'Aguardando cliente',
        'Resolvido',
        'Fechado',
        'Cancelado'
    ) NOT NULL DEFAULT 'Aberto',

    prioridade ENUM(
        'Baixa',
        'Media',
        'Alta',
        'Critica'
    ) NOT NULL,

    dataAbertura DATETIME DEFAULT CURRENT_TIMESTAMP,
    dataAtualizacao DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    dataFechamento DATETIME,

    CONSTRAINT fk_ticket_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE,

    CONSTRAINT fk_ticket_tecnico
        FOREIGN KEY (idTecnico)
        REFERENCES usuario(idUsuario)
        ON DELETE SET NULL,

    CONSTRAINT fk_ticket_categoria
        FOREIGN KEY (idCategoria)
        REFERENCES categoria(idCategoria),

    CONSTRAINT fk_ticket_sla
        FOREIGN KEY (idSLA)
        REFERENCES sla(idSLA)

) ENGINE=InnoDB;


-- =====================================================
-- TABELA RESPOSTA TICKET
-- =====================================================

CREATE TABLE respostaTicket (
    idRespostaTicket INT AUTO_INCREMENT PRIMARY KEY,

    idUsuario INT NOT NULL,
    idTicket INT NOT NULL,

    msgTicket TEXT NOT NULL,

    dataResposta DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_resposta_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE,

    CONSTRAINT fk_resposta_ticket
        FOREIGN KEY (idTicket)
        REFERENCES ticket(idTicket)
        ON DELETE CASCADE

) ENGINE=InnoDB;


-- =====================================================
-- TABELA ANEXO
-- =====================================================

CREATE TABLE anexo (
    idAnexo INT AUTO_INCREMENT PRIMARY KEY,

    idTicket INT NOT NULL,

    nomeArquivo VARCHAR(255) NOT NULL,
    caminhoArquivo VARCHAR(255) NOT NULL,

    dataUpload DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_anexo_ticket
        FOREIGN KEY (idTicket)
        REFERENCES ticket(idTicket)
        ON DELETE CASCADE

) ENGINE=InnoDB;


-- =====================================================
-- TABELA AVALIACAO TICKET
-- =====================================================

CREATE TABLE avaliacaoTicket (
    idAvaliacaoTicket INT AUTO_INCREMENT PRIMARY KEY,

    idTicket INT NOT NULL,
    idUsuario INT NOT NULL,

    nota INT NOT NULL,

    comentario TEXT,

    dataAvaliacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT ck_nota
        CHECK (nota BETWEEN 1 AND 5),

    CONSTRAINT fk_avaliacao_ticket
        FOREIGN KEY (idTicket)
        REFERENCES ticket(idTicket)
        ON DELETE CASCADE,

    CONSTRAINT fk_avaliacao_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE

) ENGINE=InnoDB;


-- =====================================================
-- TABELA HISTORICO DO TICKET
-- =====================================================

CREATE TABLE historicoTicket (
    idHistorico INT AUTO_INCREMENT PRIMARY KEY,

    idTicket INT NOT NULL,
    idUsuario INT,

    acao VARCHAR(255) NOT NULL,

    dataAcao DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_historico_ticket
        FOREIGN KEY (idTicket)
        REFERENCES ticket(idTicket)
        ON DELETE CASCADE,

    CONSTRAINT fk_historico_usuario
        FOREIGN KEY (idUsuario)
        REFERENCES usuario(idUsuario)
        ON DELETE SET NULL

) ENGINE=InnoDB;


-- =====================================================
-- ÍNDICES
-- =====================================================

CREATE INDEX idx_ticket_status
ON ticket(statusTicket);

CREATE INDEX idx_ticket_prioridade
ON ticket(prioridade);

CREATE INDEX idx_ticket_usuario
ON ticket(idUsuario);

CREATE INDEX idx_ticket_tecnico
ON ticket(idTecnico);

CREATE INDEX idx_resposta_ticket
ON respostaTicket(idTicket);

CREATE INDEX idx_historico_ticket
ON historicoTicket(idTicket);



