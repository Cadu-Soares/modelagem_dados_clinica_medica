-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : run_all.sql
-- Objetivo: Orquestrar, na ordem correta, todos os scripts do
--           projeto — schema, tabelas, índices, dados de
--           exemplo e views.
--
-- Pré-requisito: o banco "clinica_medica" já deve existir e a
-- sessão do psql já deve estar conectada a ele
-- (ver sql/00_setup/01_create_database.sql).
--
-- Execução (a partir da raiz do repositório):
--   psql -U <usuario> -d clinica_medica -f sql/run_all.sql
--
-- Observação: usamos \ir (include relative) em vez de \i, para
-- que os caminhos funcionem independentemente do diretório a
-- partir do qual o psql foi chamado.
-- =============================================================

\echo '== 1/6 Schema =='
\ir 00_setup/02_create_schema.sql

\echo '== 2/6 Tabela paciente =='
\ir 01_ddl/01_create_table_paciente.sql

\echo '== 3/6 Tabela medico =='
\ir 01_ddl/02_create_table_medico.sql

\echo '== 4/6 Tabela consulta =='
\ir 01_ddl/03_create_table_consulta.sql

\echo '== 5/6 Índices =='
\ir 01_ddl/04_create_indexes.sql

\echo '== 6/6 Dados de exemplo e views =='
\ir 02_dml/01_seed_data.sql
\ir 03_views/01_vw_consultas_detalhadas.sql

\echo '== Concluído: banco clinica_medica pronto para uso. =='
