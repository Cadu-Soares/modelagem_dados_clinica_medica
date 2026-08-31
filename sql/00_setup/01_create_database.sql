-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 01_create_database.sql
-- Objetivo: Criar o banco de dados do projeto.
-- SGBD    : PostgreSQL 14+
--
-- Execução (psql):
--   psql -U postgres -f sql/00_setup/01_create_database.sql
--
-- Este script deve ser executado uma única vez, conectado a um
-- banco de manutenção (ex.: "postgres"). Após a criação, reconecte-se
-- ao banco "clinica_medica" antes de rodar os demais scripts.
-- =============================================================

CREATE DATABASE clinica_medica
    ENCODING 'UTF8'
    TEMPLATE template0;

COMMENT ON DATABASE clinica_medica IS
    'Banco de dados da Clínica Médica — cadastro de pacientes, médicos e consultas.';

-- Próximo passo (fora deste script):
--   \c clinica_medica
--   \i sql/00_setup/02_create_schema.sql
