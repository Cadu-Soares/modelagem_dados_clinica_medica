-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 04_create_indexes.sql
-- Objetivo: Criar índices de apoio às buscas, filtros e junções
--           mais comuns do domínio.
-- SGBD    : PostgreSQL 14+
-- Depende : 01_create_table_paciente.sql, 02_create_table_medico.sql,
--           03_create_table_consulta.sql
--
-- Observação: as colunas de chave estrangeira já possuem índice
-- implícito? Não — no PostgreSQL, ao contrário da PK, uma FK NÃO
-- cria índice automaticamente. Por isso os índices abaixo em
-- consulta.id_paciente e consulta.id_medico são criados de forma
-- explícita (essenciais para performance de JOIN e para evitar
-- lock de tabela inteira em exclusões na tabela pai).
-- =============================================================

SET search_path TO clinica, public;

-- Consultas de um paciente / junções paciente ⟶ consulta
CREATE INDEX idx_consulta_paciente
    ON consulta (id_paciente);

-- Consultas de um médico / junções medico ⟶ consulta
CREATE INDEX idx_consulta_medico
    ON consulta (id_medico);

-- Filtros e ordenação por data (agenda do dia, relatórios por período)
CREATE INDEX idx_consulta_data
    ON consulta (data_consulta);

-- Filtros por situação da consulta (ex.: listar todas "AGENDADA")
CREATE INDEX idx_consulta_status
    ON consulta (status_consulta);

-- Busca de paciente por nome (autocomplete, telas de cadastro)
CREATE INDEX idx_paciente_nome
    ON paciente (nome_paciente);

-- Busca/filtro de médicos por especialidade
CREATE INDEX idx_medico_especialidade
    ON medico (especialidade_medico);
