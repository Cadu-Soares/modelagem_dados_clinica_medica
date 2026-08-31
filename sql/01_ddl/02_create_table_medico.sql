-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 02_create_table_medico.sql
-- Objetivo: Criar a tabela MEDICO (entidade forte do DER).
-- SGBD    : PostgreSQL 14+
-- =============================================================

SET search_path TO clinica, public;

CREATE TABLE medico (
    id_medico              BIGINT GENERATED ALWAYS AS IDENTITY,
    nome_medico             VARCHAR(100)  NOT NULL,
    crm                     VARCHAR(20)   NOT NULL,
    telefone_medico         VARCHAR(20),
    email_medico            VARCHAR(150),
    especialidade_medico    VARCHAR(100)  NOT NULL,
    data_cadastro           TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_medico
        PRIMARY KEY (id_medico),

    -- O CRM é único por Conselho Regional (ex.: "12345-SP"); a unicidade
    -- aqui trata o registro completo como informado no cadastro.
    CONSTRAINT uq_medico_crm
        UNIQUE (crm)
);

COMMENT ON TABLE  medico                        IS 'Cadastro dos médicos da clínica médica.';
COMMENT ON COLUMN medico.id_medico              IS 'Identificador único do médico (chave primária).';
COMMENT ON COLUMN medico.nome_medico            IS 'Nome completo do médico.';
COMMENT ON COLUMN medico.crm                    IS 'Número de registro profissional do médico (CRM + UF).';
COMMENT ON COLUMN medico.telefone_medico        IS 'Telefone de contato do médico.';
COMMENT ON COLUMN medico.email_medico           IS 'E-mail de contato do médico.';
COMMENT ON COLUMN medico.especialidade_medico   IS 'Especialidade médica principal.';
COMMENT ON COLUMN medico.data_cadastro          IS 'Data e hora (com fuso) em que o registro foi cadastrado.';
