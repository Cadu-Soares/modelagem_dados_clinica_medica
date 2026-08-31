-- =============================================================
-- Projeto : Clínica Médica — Modelagem de Dados
-- Script  : 01_fn_valida_cpf.sql   (OPCIONAL / EXTRA)
-- Objetivo: Demonstrar uma evolução do modelo — validação real
--           do dígito verificador do CPF em PL/pgSQL, indo além
--           da checagem estrutural (11 dígitos) já aplicada pela
--           CHECK CONSTRAINT "ck_paciente_cpf".
-- SGBD    : PostgreSQL 14+
--
-- Este script é INDEPENDENTE do fluxo principal de inicialização
-- (não é executado por scripts/docker-init.sh nem faz parte da
-- ordem 00→04). Ele fica documentado aqui como um próximo passo
-- possível — ver docs/05_melhorias_propostas.md.
--
-- Importante: os CPFs usados em sql/02_dml/01_seed_data.sql são
-- fictícios e NÃO passam nesta validação de dígito verificador
-- (propositalmente — são apenas sequências numéricas de exemplo).
-- Se esta função for aplicada como CHECK CONSTRAINT em um
-- ambiente real, a massa de dados de exemplo precisará ser
-- substituída por CPFs válidos (ou a constraint criada apenas em
-- um ambiente novo, sem os dados de demonstração).
-- =============================================================

SET search_path TO clinica, public;

CREATE OR REPLACE FUNCTION clinica.fn_valida_cpf(p_cpf VARCHAR)
RETURNS BOOLEAN
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
    v_cpf        VARCHAR := regexp_replace(p_cpf, '[^0-9]', '', 'g');
    v_soma       INTEGER;
    v_resto      INTEGER;
    v_digito1    INTEGER;
    v_digito2    INTEGER;
    i            INTEGER;
BEGIN
    -- Estrutura básica: 11 dígitos.
    IF v_cpf IS NULL OR LENGTH(v_cpf) <> 11 THEN
        RETURN FALSE;
    END IF;

    -- Sequências repetidas (000..., 111..., 999...) são
    -- estruturalmente válidas no cálculo, mas nunca são CPFs reais.
    IF v_cpf ~ '^(\d)\1{10}$' THEN
        RETURN FALSE;
    END IF;

    -- 1º dígito verificador
    v_soma := 0;
    FOR i IN 1..9 LOOP
        v_soma := v_soma + SUBSTRING(v_cpf FROM i FOR 1)::INTEGER * (11 - i);
    END LOOP;
    v_resto := (v_soma * 10) % 11;
    v_digito1 := CASE WHEN v_resto >= 10 THEN 0 ELSE v_resto END;

    IF v_digito1 <> SUBSTRING(v_cpf FROM 10 FOR 1)::INTEGER THEN
        RETURN FALSE;
    END IF;

    -- 2º dígito verificador
    v_soma := 0;
    FOR i IN 1..10 LOOP
        v_soma := v_soma + SUBSTRING(v_cpf FROM i FOR 1)::INTEGER * (12 - i);
    END LOOP;
    v_resto := (v_soma * 10) % 11;
    v_digito2 := CASE WHEN v_resto >= 10 THEN 0 ELSE v_resto END;

    IF v_digito2 <> SUBSTRING(v_cpf FROM 11 FOR 1)::INTEGER THEN
        RETURN FALSE;
    END IF;

    RETURN TRUE;
END;
$$;

COMMENT ON FUNCTION clinica.fn_valida_cpf(VARCHAR) IS
    'Valida os dígitos verificadores de um CPF brasileiro. Retorna TRUE/FALSE.';

-- Exemplo de uso isolado:
--   SELECT clinica.fn_valida_cpf('529.982.247-25');  -- TRUE  (CPF de exemplo válido)
--   SELECT clinica.fn_valida_cpf('111.111.111-11');  -- FALSE (sequência repetida)

-- Exemplo de como reforçar a constraint da tabela paciente
-- (executar manualmente, em ambiente com CPFs reais/válidos):
--
--   ALTER TABLE clinica.paciente
--       ADD CONSTRAINT ck_paciente_cpf_digito_verificador
--       CHECK (clinica.fn_valida_cpf(cpf));
