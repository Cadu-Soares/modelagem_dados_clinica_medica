# Melhorias Propostas / Roadmap Técnico

Este documento lista evoluções possíveis do modelo, organizadas por nível
de complexidade — da mais simples de estudar/aplicar até tópicos mais
avançados. A ideia é servir de **próximos passos de aprendizado**, não
uma lista de pendências: o schema atual (`sql/01_ddl`) já é
funcional, íntegro e normalizado sem nenhum destes itens.

## Nível 1 — Próximo passo natural

### Validação real do CPF (dígito verificador)

Hoje `ck_paciente_cpf` garante apenas que o CPF tem 11 dígitos numéricos.
Já existe, pronto para estudo, um exemplo completo do algoritmo de
validação do dígito verificador em PL/pgSQL:
[`sql/05_extras/01_fn_valida_cpf.sql`](../sql/05_extras/01_fn_valida_cpf.sql).
Ele não está aplicado por padrão porque os CPFs da massa de exemplo são
fictícios e não passariam nessa validação — é um ótimo exercício para
rodar isoladamente e entender função em PL/pgSQL + `CHECK CONSTRAINT`
baseada em função.

### Coluna de auditoria `data_atualizacao`

Hoje só existe `data_cadastro` (quando o registro foi criado). Adicionar
`data_atualizacao TIMESTAMPTZ` + um `TRIGGER BEFORE UPDATE` que a
atualiza automaticamente é um exercício clássico de PL/pgSQL e resolve
uma pergunta muito comum em entrevistas técnicas: "como saber quando um
registro mudou pela última vez?".

## Nível 2 — Evoluções de modelagem

### Normalizar domínios fechados em tabelas de apoio

`status_consulta` e `especialidade_medico` hoje são `VARCHAR` com
`CHECK` (o segundo nem isso). Uma evolução natural para 3FN "mais
estrita" seria extrair tabelas de domínio:

```sql
CREATE TABLE status_consulta (
    id_status   SMALLINT PRIMARY KEY,
    descricao   VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE especialidade (
    id_especialidade  SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome              VARCHAR(100) NOT NULL UNIQUE
);
```

**Quando vale a pena:** quando o domínio cresce (dezenas de
especialidades, necessidade de metadados por especialidade — ex.: tempo
médio de consulta, valor da consulta) ou quando outra tabela do sistema
precisa referenciar esse mesmo domínio. Para o tamanho atual do projeto,
o `CHECK CONSTRAINT` já garante integridade com muito menos complexidade
— trocar um pelo outro é uma decisão de trade-off, não uma correção.

### Inativação lógica (soft delete) de paciente/médico

Hoje, `ON DELETE RESTRICT` impede excluir paciente/médico com consultas
associadas — o que é correto para preservar o histórico, mas não deixa
claro como "desativar" um médico que saiu da clínica. Uma coluna
`ativo BOOLEAN NOT NULL DEFAULT TRUE` (com índice parcial
`WHERE ativo = TRUE` para acelerar buscas de "ativos") resolve isso sem
apagar nada.

## Nível 3 — Produção / escala

### Auditoria completa (quem alterou o quê)

Uma tabela `auditoria` (ou a extensão `pgaudit`) registrando usuário,
timestamp, operação (`INSERT`/`UPDATE`/`DELETE`) e valores antigo/novo
via `TRIGGER` — essencial em prontuário eletrônico por exigência legal e
de compliance.

### LGPD e dados sensíveis

CPF, telefone, e-mail e endereço são dados pessoais; diagnóstico e
observações são dados sensíveis de saúde. Para um ambiente real (não
apenas de portfólio), seria necessário: criptografia em repouso,
controle de acesso por papel (`ROLE`) com `ROW LEVEL SECURITY`,
política de retenção/anonimização e log de acesso a prontuário — a nota
técnica do documento original de implementação já sinaliza esse ponto.

### Particionamento de `consulta` por data

Em um volume real de anos de operação, particionar `consulta` por
`RANGE (data_consulta)` (ex.: uma partição por ano) mantém os índices
menores e acelera consultas que já filtram por período — um padrão comum
para tabelas de eventos que só crescem.

### Autenticação, papéis e permissões

Usuários de aplicação distintos (recepção, médico, administrador) com
`GRANT`/`REVOKE` por schema/tabela, em vez de uma única credencial com
acesso total ao banco.

### Módulos futuros do domínio

Como observado no documento de implementação original: agenda/horários
de atendimento, convênios/planos de saúde, prontuário eletrônico
completo e faturamento são extensões naturais deste modelo — cada um
constituiria novas entidades relacionadas a `paciente`, `medico` e
`consulta`, sem exigir mudanças estruturais no que já existe.

### Testes automatizados de schema

Uso de [`pgTAP`](https://pgtap.org/) para testes automatizados de
constraints, triggers e views (ex.: "inserir consulta sem paciente deve
falhar"), rodando em CI a cada alteração no schema.

---

Veja também: [Decisões Técnicas](04_decisoes_tecnicas.md) ·
[Modelo Lógico](02_modelo_logico.md)
