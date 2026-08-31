# Dicionário de Dados

Descrição campo a campo de todas as tabelas do schema `clinica`. Fonte de
verdade: os `COMMENT ON` de cada script em [`sql/01_ddl`](../sql/01_ddl)
(consultáveis também via `\d+ clinica.<tabela>` no `psql` ou pela
`information_schema`).

**Convenções:** `PK` = chave primária · `FK` = chave estrangeira ·
`UK` = chave única (`UNIQUE`) · `NN` = `NOT NULL`.

## Tabela `paciente`

Cadastro dos pacientes da clínica médica.

| Coluna              | Tipo            | PK/FK/UK | NN  | Descrição                                                   |
|---------------------|-----------------|:--------:|:---:|---------------------------------------------------------------|
| `id_paciente`       | `BIGINT`        | PK       | ✔   | Identificador único do paciente, gerado pelo PostgreSQL.       |
| `nome_paciente`     | `VARCHAR(100)`  |          | ✔   | Nome completo do  paciente.                                     |
| `cpf`                | `VARCHAR(11)`   | UK       | ✔   | CPF, somente dígitos (sem pontuação). Ver `ck_paciente_cpf`.   |
| `data_nascimento`   | `DATE`          |          | ✔   | Data de nascimento; não pode ser posterior a hoje.             |
| `sexo`               | `CHAR(1)`       |          |     | `M`, `F` ou `O` (outro / não informado).                       |
| `telefone_paciente` | `VARCHAR(20)`   |          |     | Telefone de contato.                                            |
| `email_paciente`    | `VARCHAR(150)`  |          |     | E-mail de contato.                                               |
| `endereco`           | `VARCHAR(255)`  |          |     | Endereço completo.                                               |
| `data_cadastro`     | `TIMESTAMPTZ`   |          | ✔   | Data/hora de criação do registro (fuso horário preservado).    |

**Constraints:** `pk_paciente` · `uq_paciente_cpf` ·
`ck_paciente_cpf CHECK (cpf ~ '^[0-9]{11}$')` ·
`ck_paciente_sexo CHECK (sexo IN ('M','F','O'))` ·
`ck_paciente_data_nascimento CHECK (data_nascimento <= CURRENT_DATE)`.

## Tabela `medico`

Cadastro dos médicos da clínica médica.

| Coluna                 | Tipo            | PK/FK/UK | NN  | Descrição                                        |
|------------------------|-----------------|:--------:|:---:|-----------------------------------------------------|
| `id_medico`            | `BIGINT`        | PK       | ✔   | Identificador único do médico, gerado pelo PostgreSQL. |
| `nome_medico`          | `VARCHAR(100)`  |          | ✔   | Nome completo do médico.                             |
| `crm`                   | `VARCHAR(20)`   | UK       | ✔   | Registro profissional (CRM + UF, ex.: `45210-SP`).   |
| `telefone_medico`      | `VARCHAR(20)`   |          |     | Telefone de contato.                                  |
| `email_medico`         | `VARCHAR(150)`  |          |     | E-mail de contato.                                    |
| `especialidade_medico` | `VARCHAR(100)`  |          | ✔   | Especialidade médica principal.                       |
| `data_cadastro`        | `TIMESTAMPTZ`   |          | ✔   | Data/hora de criação do registro.                     |

**Constraints:** `pk_medico` · `uq_medico_crm`.

## Tabela `consulta`

Entidade associativa: registra cada atendimento e resolve o relacionamento
N:N entre `paciente` e `medico`.

| Coluna              | Tipo            | PK/FK/UK | NN  | Descrição                                                       |
|---------------------|-----------------|:--------:|:---:|---------------------------------------------------------------------|
| `id_consulta`       | `BIGINT`        | PK       | ✔   | Identificador único da consulta.                                    |
| `id_paciente`       | `BIGINT`        | FK       | ✔   | Paciente atendido (→ `paciente.id_paciente`).                       |
| `id_medico`         | `BIGINT`        | FK       | ✔   | Médico responsável (→ `medico.id_medico`).                          |
| `data_consulta`     | `DATE`          |          | ✔   | Data do atendimento.                                                  |
| `hora_consulta`     | `TIME`          |          | ✔   | Horário do atendimento.                                               |
| `motivo_consulta`   | `VARCHAR(255)`  |          |     | Motivo relatado pelo paciente/recepção.                              |
| `diagnostico`        | `VARCHAR(255)`  |          |     | Diagnóstico registrado ao final do atendimento.                      |
| `observacoes`        | `TEXT`          |          |     | Observações livres do profissional.                                  |
| `status_consulta`   | `VARCHAR(20)`   |          | ✔   | Situação atual; default `'AGENDADA'`. Ver domínio abaixo.            |
| `data_cadastro`     | `TIMESTAMPTZ`   |          | ✔   | Data/hora de criação do registro.                                     |

**Domínio de `status_consulta`:**

| Valor              | Significado                                              |
|---------------------|------------------------------------------------------------|
| `AGENDADA`          | Consulta marcada, ainda não confirmada pelo paciente.      |
| `CONFIRMADA`        | Paciente confirmou presença.                                |
| `REALIZADA`         | Atendimento efetivamente ocorreu.                            |
| `CANCELADA`         | Consulta cancelada antes da data.                            |
| `NAO_COMPARECEU`    | Paciente não compareceu ("no-show").                          |

**Constraints:** `pk_consulta` · `fk_consulta_paciente` (`ON UPDATE CASCADE
ON DELETE RESTRICT`) · `fk_consulta_medico` (idem) ·
`ck_consulta_status` · `uq_consulta_medico_horario` ·
`uq_consulta_paciente_horario`.

## Índices

| Índice                        | Tabela      | Coluna(s)              | Propósito                                    |
|--------------------------------|-------------|--------------------------|-----------------------------------------------|
| `idx_consulta_paciente`       | `consulta`  | `id_paciente`            | JOINs e listagem de consultas por paciente.   |
| `idx_consulta_medico`         | `consulta`  | `id_medico`              | JOINs e listagem de consultas por médico.     |
| `idx_consulta_data`           | `consulta`  | `data_consulta`          | Filtros/ordenação por período (agenda).        |
| `idx_consulta_status`         | `consulta`  | `status_consulta`        | Filtros por situação da consulta.              |
| `idx_paciente_nome`           | `paciente`  | `nome_paciente`          | Busca de paciente por nome.                    |
| `idx_medico_especialidade`    | `medico`    | `especialidade_medico`   | Filtro/busca de médicos por especialidade.     |

## View analítica

| Objeto                       | Tipo | Descrição                                                                   |
|-------------------------------|------|---------------------------------------------------------------------------------|
| `vw_consultas_detalhadas`    | VIEW | `consulta` já unida a `paciente` e `medico`, com idade calculada do paciente. Base das consultas em [`sql/04_queries`](../sql/04_queries). |
