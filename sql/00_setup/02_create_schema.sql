-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 02_create_schema.sql
-- Objetivo: Criar o schema dedicado ao domínio da clínica e
--           direcionar a sessão para ele.
-- SGBD    : PostgreSQL 14+
--
-- Pré-requisito: conectado ao banco "clinica_medica".
-- Execução (psql):
--   \c clinica_medica
--   \i sql/00_setup/02_create_schema.sql
--
-- Por que um schema dedicado (e não "public"):
--   * Isola os objetos do domínio "clínica" de outros domínios
--     que eventualmente coexistam no mesmo banco/servidor.
--   * Facilita o controle de privilégios por schema (GRANT/REVOKE).
--   * Evita colisão de nomes com extensões ou outras aplicações.
-- =============================================================

CREATE SCHEMA IF NOT EXISTS clinica
    AUTHORIZATION CURRENT_USER;

COMMENT ON SCHEMA clinica IS
    'Schema que agrupa todas as tabelas, views e objetos do domínio da clínica médica.';

SET search_path TO clinica, public;
