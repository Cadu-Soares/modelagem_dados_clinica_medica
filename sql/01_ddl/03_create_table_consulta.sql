-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 03_create_table_consulta.sql
-- Objetivo: Criar a tabela CONSULTA — entidade associativa que
--           resolve o relacionamento N:N entre PACIENTE e MEDICO,
--           registrando cada atendimento (1:N a partir de ambos).
-- SGBD    : PostgreSQL 14+
-- Depende : 01_create_table_paciente.sql, 02_create_table_medico.sql
-- =============================================================

SET search_path TO clinica, public;

CREATE TABLE consulta (
    id_consulta          BIGINT GENERATED ALWAYS AS IDENTITY,
    id_paciente          BIGINT        NOT NULL,
    id_medico            BIGINT        NOT NULL,
    data_consulta        DATE          NOT NULL,
    hora_consulta        TIME          NOT NULL,
    motivo_consulta      VARCHAR(255),
    diagnostico          VARCHAR(255),
    observacoes          TEXT,
    status_consulta      VARCHAR(20)   NOT NULL DEFAULT 'AGENDADA',
    data_cadastro        TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_consulta
        PRIMARY KEY (id_consulta),

    -- Um paciente não pode ser excluído enquanto possuir consultas
    -- (preserva o histórico clínico); atualizações de id propagam em cascata.
    CONSTRAINT fk_consulta_paciente
        FOREIGN KEY (id_paciente)
        REFERENCES paciente (id_paciente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    -- Mesmo racional aplicado ao médico.
    CONSTRAINT fk_consulta_medico
        FOREIGN KEY (id_medico)
        REFERENCES medico (id_medico)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT ck_consulta_status
        CHECK (
            status_consulta IN (
                'AGENDADA',
                'CONFIRMADA',
                'REALIZADA',
                'CANCELADA',
                'NAO_COMPARECEU'
            )
        ),

    -- Um mesmo médico não pode ter duas consultas no exato mesmo horário.
    CONSTRAINT uq_consulta_medico_horario
        UNIQUE (id_medico, data_consulta, hora_consulta),

    -- Um mesmo paciente não pode ter duas consultas no exato mesmo horário.
    CONSTRAINT uq_consulta_paciente_horario
        UNIQUE (id_paciente, data_consulta, hora_consulta)
);

COMMENT ON TABLE  consulta                    IS 'Entidade associativa: registra cada atendimento, resolvendo o N:N entre paciente e médico.';
COMMENT ON COLUMN consulta.id_consulta        IS 'Identificador único da consulta (chave primária).';
COMMENT ON COLUMN consulta.id_paciente        IS 'Paciente atendido nesta consulta (chave estrangeira para paciente).';
COMMENT ON COLUMN consulta.id_medico          IS 'Médico responsável por esta consulta (chave estrangeira para medico).';
COMMENT ON COLUMN consulta.data_consulta      IS 'Data em que a consulta ocorre/ocorreu.';
COMMENT ON COLUMN consulta.hora_consulta      IS 'Horário em que a consulta ocorre/ocorreu.';
COMMENT ON COLUMN consulta.motivo_consulta    IS 'Motivo relatado para a consulta.';
COMMENT ON COLUMN consulta.diagnostico        IS 'Diagnóstico registrado ao final do atendimento.';
COMMENT ON COLUMN consulta.observacoes        IS 'Observações livres do profissional sobre o atendimento.';
COMMENT ON COLUMN consulta.status_consulta    IS 'Situação da consulta: AGENDADA, CONFIRMADA, REALIZADA, CANCELADA ou NAO_COMPARECEU.';
COMMENT ON COLUMN consulta.data_cadastro      IS 'Data e hora (com fuso) em que o registro foi criado no sistema.';
