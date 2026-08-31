-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 01_seed_data.sql
-- Objetivo: Popular o banco com uma massa de dados fictícia,
--           usada para demonstrar o modelo e apoiar as consultas
--           analíticas em sql/04_queries.
-- SGBD    : PostgreSQL 14+
-- Depende : todos os scripts de sql/01_ddl
--
-- Aviso: todos os nomes, CPFs, CRMs e demais dados abaixo são
-- fictícios (não correspondem a pessoas reais) e servem
-- exclusivamente para fins de demonstração do modelo de dados.
-- As "consultas" abaixo foram calibradas para a data de
-- referência 2026-08-31: atendimentos passados aparecem como
-- REALIZADA / CANCELADA / NAO_COMPARECEU e atendimentos futuros
-- aparecem como AGENDADA / CONFIRMADA.
-- =============================================================

SET search_path TO clinica, public;

BEGIN;

-- -------------------------------------------------------------
-- MÉDICOS
-- -------------------------------------------------------------
INSERT INTO medico (nome_medico, crm, telefone_medico, email_medico, especialidade_medico)
VALUES
    ('Beatriz Nogueira Lima',    '45210-SP', '(11) 98211-3344', 'beatriz.lima@exemplo.com',   'Cardiologia'),
    ('Rafael Andrade Souza',     '33871-SP', '(11) 97633-2210', 'rafael.souza@exemplo.com',   'Clínica Geral'),
    ('Camila Duarte Ferreira',   '51269-RJ', '(21) 96544-8890', 'camila.ferreira@exemplo.com','Dermatologia'),
    ('Thiago Martins Rocha',     '27845-MG', '(31) 99087-1123', 'thiago.rocha@exemplo.com',   'Ortopedia'),
    ('Larissa Pereira Gomes',    '60142-SP', '(11) 98456-7701', 'larissa.gomes@exemplo.com',  'Pediatria');

-- -------------------------------------------------------------
-- PACIENTES
-- -------------------------------------------------------------
INSERT INTO paciente (nome_paciente, cpf, data_nascimento, sexo, telefone_paciente, email_paciente, endereco)
VALUES
    ('João Vitor Almeida Costa',    '10920384756', '1985-03-14', 'M', '(11) 91234-5566', 'joao.costa@exemplo.com',    'Rua das Acácias, 120 - São Paulo/SP'),
    ('Maria Eduarda Santos Ribeiro','20938475610', '1990-07-22', 'F', '(11) 92345-6677', 'maria.ribeiro@exemplo.com', 'Av. Paulista, 900 - São Paulo/SP'),
    ('Pedro Henrique Oliveira Lima','30947582619', '1978-11-05', 'M', '(21) 93456-7788', 'pedro.lima@exemplo.com',    'Rua do Catete, 45 - Rio de Janeiro/RJ'),
    ('Ana Clara Ferreira Souza',    '40958612734', '2013-01-30', 'F', '(11) 94567-8899', 'ana.souza@exemplo.com',     'Rua Augusta, 300 - São Paulo/SP'),
    ('Lucas Gabriel Barros Mendes', '50961723845', '1995-09-18', 'M', '(31) 95678-9900', 'lucas.mendes@exemplo.com',  'Av. Afonso Pena, 500 - Belo Horizonte/MG'),
    ('Juliana Alves Carvalho',      '60972834951', '1988-04-27', 'F', '(11) 96789-0011', 'juliana.carvalho@exemplo.com','Rua Oscar Freire, 88 - São Paulo/SP'),
    ('Rodrigo Nunes Pereira',       '70983945162', '1972-12-09', 'M', '(21) 97890-1122', 'rodrigo.pereira@exemplo.com','Rua Voluntários da Pátria, 210 - Rio de Janeiro/RJ'),
    ('Fernanda Costa Martins',      '80994056273', '1999-06-15', 'F', '(11) 98901-2233', 'fernanda.martins@exemplo.com','Rua Haddock Lobo, 77 - São Paulo/SP'),
    ('Gabriel Rocha Teixeira',      '91005167384', '2018-02-28', 'M', '(31) 99012-3344', 'gabriel.teixeira@exemplo.com','Av. Amazonas, 150 - Belo Horizonte/MG'),
    ('Camila Rodrigues Dias',       '11016278495', '1993-10-03', 'F', '(11) 90123-4455', 'camila.dias@exemplo.com',   'Rua Consolação, 400 - São Paulo/SP');

-- -------------------------------------------------------------
-- CONSULTAS
-- Resolvidas via CPF/CRM (chaves naturais) em vez de IDs fixos,
-- para não depender da sequência gerada pelo IDENTITY.
-- -------------------------------------------------------------
INSERT INTO consulta (
    id_paciente, id_medico, data_consulta, hora_consulta,
    motivo_consulta, diagnostico, observacoes, status_consulta
)
SELECT
    p.id_paciente, m.id_medico,
    v.data_consulta::date, v.hora_consulta::time,
    v.motivo_consulta, v.diagnostico, v.observacoes, v.status_consulta
FROM (VALUES
    -- cpf,          crm,        data,         hora,    motivo,                              diagnostico,                              observacoes,                                                        status
    ('10920384756','45210-SP','2026-01-12','09:00','Dor no peito e falta de ar',        'Hipertensão arterial leve',              'Orientado a reduzir consumo de sódio; retorno em 90 dias.',        'REALIZADA'),
    ('10920384756','33871-SP','2026-02-20','14:30','Check-up anual',                    'Sem alterações relevantes',              'Exames de rotina solicitados.',                                    'REALIZADA'),
    ('20938475610','33871-SP','2026-01-15','08:00','Febre e dor de garganta',           'Faringite viral',                        'Repouso e hidratação recomendados.',                               'REALIZADA'),
    ('20938475610','51269-RJ','2026-03-05','10:00','Manchas na pele',                   'Dermatite de contato',                   'Corticoide tópico prescrito por 7 dias.',                          'REALIZADA'),
    ('30947582619','27845-MG','2026-01-22','11:00','Dor lombar após esforço físico',    'Lombalgia mecânica',                     'Encaminhado para fisioterapia.',                                   'REALIZADA'),
    ('30947582619','27845-MG','2026-04-10','11:00','Retorno pós-fisioterapia',          'Melhora clínica significativa',          'Alta do acompanhamento ortopédico.',                               'REALIZADA'),
    ('30947582619','45210-SP','2026-08-05','09:30','Avaliação cardiológica preventiva', 'Exames normais para a idade',            'Recomendado retorno anual.',                                       'REALIZADA'),
    ('40958612734','60142-SP','2026-02-02','09:30','Consulta pediátrica de rotina',     'Desenvolvimento adequado para a idade',  'Vacinação em dia.',                                                'REALIZADA'),
    ('40958612734','51269-RJ','2026-05-14','15:00','Acne persistente',                  NULL,                                      'Paciente não compareceu; sem contato prévio de cancelamento.',    'NAO_COMPARECEU'),
    ('50961723845','33871-SP','2026-01-30','16:00','Dor abdominal',                     'Gastrite',                                'Omeprazol prescrito e ajuste alimentar.',                          'REALIZADA'),
    ('50961723845','45210-SP','2026-09-15','09:00','Avaliação cardiológica de rotina',  NULL,                                      NULL,                                                                'AGENDADA'),
    ('60972834951','51269-RJ','2026-03-11','13:00','Alergia cutânea',                   'Urticária alérgica',                     'Anti-histamínico prescrito.',                                      'REALIZADA'),
    ('60972834951','33871-SP','2026-06-02','10:30','Consulta de rotina',                NULL,                                      'Paciente cancelou com antecedência.',                              'CANCELADA'),
    ('70983945162','33871-SP','2026-02-08','08:30','Tosse persistente',                 'Bronquite aguda',                        'Prescrito xarope expectorante e repouso.',                         'REALIZADA'),
    ('70983945162','27845-MG','2026-04-25','11:30','Dor no joelho direito',             'Tendinite patelar',                      'Encaminhado para fisioterapia.',                                   'REALIZADA'),
    ('70983945162','33871-SP','2026-09-10','08:30','Retorno de acompanhamento',         NULL,                                      NULL,                                                                'CONFIRMADA'),
    ('80994056273','51269-RJ','2026-03-19','14:00','Avaliação dermatológica de rotina', 'Pele saudável, sem achados',             'Uso de protetor solar reforçado.',                                 'REALIZADA'),
    ('80994056273','45210-SP','2026-07-07','09:00','Palpitações ocasionais',            NULL,                                      NULL,                                                                'NAO_COMPARECEU'),
    ('91005167384','60142-SP','2026-01-20','10:00','Consulta pediátrica de rotina',     'Desenvolvimento adequado para a idade',  'Próxima dose de vacina agendada.',                                 'REALIZADA'),
    ('91005167384','60142-SP','2026-07-21','10:00','Retorno de acompanhamento pediátrico','Quadro estável',                       'Manter acompanhamento semestral.',                                 'REALIZADA'),
    ('11016278495','33871-SP','2026-02-14','15:30','Dor de cabeça recorrente',          'Enxaqueca',                               'Encaminhada para investigação neurológica.',                       'REALIZADA'),
    ('11016278495','27845-MG','2026-05-02','11:00','Dor no ombro',                      'Bursite',                                 'Anti-inflamatório prescrito por 5 dias.',                          'REALIZADA'),
    ('11016278495','33871-SP','2026-09-22','15:30','Retorno de avaliação',              NULL,                                      NULL,                                                                'AGENDADA'),
    ('10920384756','27845-MG','2026-06-11','10:00','Dor no cotovelo',                   'Epicondilite lateral',                   'Órtese recomendada e repouso relativo.',                           'REALIZADA'),
    ('20938475610','45210-SP','2026-10-05','09:00','Avaliação cardiológica',            NULL,                                      NULL,                                                                'CONFIRMADA')
) AS v(cpf, crm, data_consulta, hora_consulta, motivo_consulta, diagnostico, observacoes, status_consulta)
JOIN paciente p ON p.cpf = v.cpf
JOIN medico   m ON m.crm = v.crm;

COMMIT;

-- Conferência rápida das quantidades carregadas
SELECT 'paciente' AS tabela, COUNT(*) AS registros FROM paciente
UNION ALL
SELECT 'medico',   COUNT(*) FROM medico
UNION ALL
SELECT 'consulta', COUNT(*) FROM consulta;
