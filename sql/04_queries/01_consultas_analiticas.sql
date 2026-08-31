-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 01_consultas_analiticas.sql
-- Objetivo: Bateria de consultas analíticas sobre o modelo,
--           demonstrando o uso prático do schema (agregações,
--           janelas, CTEs) sobre os dados de exemplo em
--           sql/02_dml/01_seed_data.sql.
-- SGBD    : PostgreSQL 14+
-- =============================================================

SET search_path TO clinica, public;

-- -------------------------------------------------------------
-- 1) Distribuição de consultas por status
-- -------------------------------------------------------------
SELECT
    status_consulta,
    COUNT(*)                                              AS total_consultas,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS percentual
FROM consulta
GROUP BY status_consulta
ORDER BY total_consultas DESC;


-- -------------------------------------------------------------
-- 2) Ranking de médicos por volume de consultas realizadas
-- -------------------------------------------------------------
SELECT
    m.nome_medico,
    m.especialidade_medico,
    COUNT(*) FILTER (WHERE c.status_consulta = 'REALIZADA') AS consultas_realizadas,
    RANK() OVER (
        ORDER BY COUNT(*) FILTER (WHERE c.status_consulta = 'REALIZADA') DESC
    )                                                         AS posicao_ranking
FROM medico m
JOIN consulta c ON c.id_medico = m.id_medico
GROUP BY m.id_medico, m.nome_medico, m.especialidade_medico
ORDER BY posicao_ranking;


-- -------------------------------------------------------------
-- 3) Taxa de não comparecimento (no-show) por especialidade
--    Indicador operacional clássico de clínicas/hospitais.
-- -------------------------------------------------------------
SELECT
    m.especialidade_medico,
    COUNT(*)                                                    AS total_consultas,
    COUNT(*) FILTER (WHERE c.status_consulta = 'NAO_COMPARECEU') AS total_no_show,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE c.status_consulta = 'NAO_COMPARECEU')
        / NULLIF(COUNT(*), 0),
        1
    )                                                            AS taxa_no_show_pct
FROM consulta c
JOIN medico m ON m.id_medico = c.id_medico
GROUP BY m.especialidade_medico
ORDER BY taxa_no_show_pct DESC NULLS LAST;


-- -------------------------------------------------------------
-- 4) Pacientes atendidos por mais de um médico
--    Evidencia, nos dados, o relacionamento N:N entre
--    PACIENTE e MEDICO resolvido pela entidade CONSULTA.
-- -------------------------------------------------------------
SELECT
    p.nome_paciente,
    COUNT(DISTINCT c.id_medico)               AS qtd_medicos_distintos,
    STRING_AGG(DISTINCT m.especialidade_medico, ', ' ORDER BY m.especialidade_medico) AS especialidades
FROM paciente p
JOIN consulta c ON c.id_paciente = p.id_paciente
JOIN medico   m ON m.id_medico   = c.id_medico
GROUP BY p.id_paciente, p.nome_paciente
HAVING COUNT(DISTINCT c.id_medico) > 1
ORDER BY qtd_medicos_distintos DESC, p.nome_paciente;


-- -------------------------------------------------------------
-- 5) Volume de consultas por mês (série temporal)
-- -------------------------------------------------------------
SELECT
    TO_CHAR(DATE_TRUNC('month', data_consulta), 'YYYY-MM') AS mes_referencia,
    COUNT(*)                                                AS total_consultas
FROM consulta
GROUP BY DATE_TRUNC('month', data_consulta)
ORDER BY DATE_TRUNC('month', data_consulta);


-- -------------------------------------------------------------
-- 6) Pacientes com maior número de consultas registradas
--    (independente de status), usando a view analítica.
-- -------------------------------------------------------------
SELECT
    nome_paciente,
    idade_paciente,
    COUNT(*) AS total_consultas
FROM vw_consultas_detalhadas
GROUP BY id_paciente, nome_paciente, idade_paciente
ORDER BY total_consultas DESC, nome_paciente
LIMIT 5;


-- -------------------------------------------------------------
-- 7) Agenda futura: próximas consultas confirmadas ou agendadas
-- -------------------------------------------------------------
SELECT
    data_consulta,
    hora_consulta,
    nome_paciente,
    nome_medico,
    especialidade_medico,
    status_consulta
FROM vw_consultas_detalhadas
WHERE status_consulta IN ('AGENDADA', 'CONFIRMADA')
  AND data_consulta >= CURRENT_DATE
ORDER BY data_consulta, hora_consulta;


-- -------------------------------------------------------------
-- 8) Histórico cronológico de atendimentos de um paciente
--    (substitua o CPF pelo paciente desejado).
--    Útil como base para telas de "prontuário"/linha do tempo.
-- -------------------------------------------------------------
SELECT
    data_consulta,
    hora_consulta,
    nome_medico,
    especialidade_medico,
    motivo_consulta,
    diagnostico,
    status_consulta,
    LAG(data_consulta) OVER (ORDER BY data_consulta, hora_consulta) AS consulta_anterior
FROM vw_consultas_detalhadas
WHERE cpf_paciente = '10920384756'
ORDER BY data_consulta, hora_consulta;
