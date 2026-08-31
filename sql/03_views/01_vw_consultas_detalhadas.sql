-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 01_vw_consultas_detalhadas.sql
-- Objetivo: View analítica que junta CONSULTA com PACIENTE e
--           MEDICO, evitando repetir esse JOIN em cada consulta
--           de negócio/relatório.
-- SGBD    : PostgreSQL 14+
-- Depende : todos os scripts de sql/01_ddl
-- =============================================================

SET search_path TO clinica, public;

CREATE OR REPLACE VIEW vw_consultas_detalhadas AS
SELECT
    c.id_consulta,
    c.data_consulta,
    c.hora_consulta,
    c.status_consulta,
    c.motivo_consulta,
    c.diagnostico,
    c.observacoes,
    p.id_paciente,
    p.nome_paciente,
    p.cpf                    AS cpf_paciente,
    DATE_PART('year', AGE(p.data_nascimento)) AS idade_paciente,
    m.id_medico,
    m.nome_medico,
    m.crm,
    m.especialidade_medico
FROM consulta c
JOIN paciente p ON p.id_paciente = c.id_paciente
JOIN medico   m ON m.id_medico   = c.id_medico;

COMMENT ON VIEW vw_consultas_detalhadas IS
    'Consulta analítica: cada linha representa um atendimento com os dados de paciente e médico já unidos.';
