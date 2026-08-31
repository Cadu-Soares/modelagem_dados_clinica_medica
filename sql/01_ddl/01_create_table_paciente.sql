-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 01_create_table_paciente.sql
-- Objetivo: Criar a tabela PACIENTE (entidade forte do DER).
-- SGBD    : PostgreSQL 14+
-- =============================================================

SET search_path TO clinica, public;

CREATE TABLE paciente (
    id_paciente         BIGINT GENERATED ALWAYS AS IDENTITY,
    nome_paciente        VARCHAR(100)  NOT NULL,
    cpf                  VARCHAR(11)   NOT NULL,
    data_nascimento      DATE          NOT NULL,
    sexo                 CHAR(1),
    telefone_paciente    VARCHAR(20),
    email_paciente       VARCHAR(150),
    endereco             VARCHAR(255),
    data_cadastro        TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_paciente
        PRIMARY KEY (id_paciente),

    CONSTRAINT uq_paciente_cpf
        UNIQUE (cpf),

    -- Garante 11 dígitos numéricos (CPF sem máscara).
    -- A validação do dígito verificador fica a cargo da camada de
    -- aplicação ou da função opcional em sql/05_extras/01_fn_valida_cpf.sql.
    CONSTRAINT ck_paciente_cpf
        CHECK (cpf ~ '^[0-9]{11}$'),

    CONSTRAINT ck_paciente_sexo
        CHECK (sexo IN ('M', 'F', 'O')),

    CONSTRAINT ck_paciente_data_nascimento
        CHECK (data_nascimento <= CURRENT_DATE)
);

COMMENT ON TABLE  paciente                     IS 'Cadastro dos pacientes da clínica médica.';
COMMENT ON COLUMN paciente.id_paciente         IS 'Identificador único do paciente (chave primária).';
COMMENT ON COLUMN paciente.nome_paciente       IS 'Nome completo do paciente.';
COMMENT ON COLUMN paciente.cpf                 IS 'CPF do paciente, armazenado apenas com dígitos (sem máscara).';
COMMENT ON COLUMN paciente.data_nascimento     IS 'Data de nascimento do paciente.';
COMMENT ON COLUMN paciente.sexo                IS 'Sexo do paciente: M (masculino), F (feminino) ou O (outro/não informado).';
COMMENT ON COLUMN paciente.telefone_paciente   IS 'Telefone de contato do paciente.';
COMMENT ON COLUMN paciente.email_paciente      IS 'E-mail de contato do paciente.';
COMMENT ON COLUMN paciente.endereco            IS 'Endereço completo do paciente.';
COMMENT ON COLUMN paciente.data_cadastro       IS 'Data e hora (com fuso) em que o registro foi cadastrado.';
