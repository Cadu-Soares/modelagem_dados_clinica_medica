# Modelo Lógico

Tradução do [modelo conceitual](01_modelo_conceitual.md) para o modelo
relacional, já no vocabulário do PostgreSQL (tipos, chaves e restrições).
Script correspondente: [`sql/01_ddl`](../sql/01_ddl).

## 1. Visão geral das tabelas

```
paciente (1) ───< (N) consulta (N) >─── (1) medico
```

| Tabela      | Papel no modelo               | Chave primária  |
|-------------|--------------------------------|-----------------|
| `paciente`  | Entidade forte                 | `id_paciente`   |
| `medico`    | Entidade forte                 | `id_medico`     |
| `consulta`  | Entidade associativa (evento)  | `id_consulta`   |

Todas as tabelas vivem no schema `clinica` (não no `public`) — ver
[Decisões Técnicas](04_decisoes_tecnicas.md#schema-dedicado).

## 2. Normalização

O modelo está em **3ª Forma Normal (3NF)**:

- **1FN** — todos os atributos são atômicos (ex.: não há uma coluna
  "telefones" com múltiplos números separados por vírgula).
- **2FN** — não há tabela com chave composta contendo atributos que
  dependam apenas de parte da chave (`consulta` tem chave primária simples
  `id_consulta`, não uma chave composta `(id_paciente, id_medico)`).
- **3FN** — não há dependências transitivas: por exemplo,
  `especialidade_medico` depende apenas de `id_medico`, nunca é repetida em
  `consulta`; dados de paciente e médico não são duplicados na tabela
  `consulta`, que armazena apenas as chaves estrangeiras e os atributos que
  pertencem exclusivamente ao evento "consulta" (`data_consulta`,
  `motivo_consulta`, `diagnostico` etc.).

Isso evita redundância e as anomalias de atualização que ela causaria
(ex.: atualizar a especialidade de um médico em uma consulta e esquecer de
atualizar nas demais).

## 3. Estrutura das tabelas

### `paciente`

| Coluna              | Tipo          | Regras                                     |
|---------------------|---------------|--------------------------------------------|
| `id_paciente`       | `BIGINT`      | PK, `GENERATED ALWAYS AS IDENTITY`         |
| `nome_paciente`     | `VARCHAR(100)`| `NOT NULL`                                 |
| `cpf`               | `VARCHAR(11)` | `NOT NULL`, `UNIQUE`, formato `[0-9]{11}`  |
| `data_nascimento`   | `DATE`        | `NOT NULL`, não pode ser data futura       |
| `sexo`              | `CHAR(1)`     | `M`, `F` ou `O`                            |
| `telefone_paciente` | `VARCHAR(20)` | opcional                                   |
| `email_paciente`    | `VARCHAR(150)`| opcional                                   |
| `endereco`          | `VARCHAR(255)`| opcional                                   |
| `data_cadastro`     | `TIMESTAMPTZ` | `NOT NULL`, default `CURRENT_TIMESTAMP`    |

### `medico`

| Coluna                 | Tipo          | Regras                                  |
|------------------------|---------------|-----------------------------------------|
| `id_medico`            | `BIGINT`      | PK, `GENERATED ALWAYS AS IDENTITY`      |
| `nome_medico`          | `VARCHAR(100)`| `NOT NULL`                              |
| `crm`                   | `VARCHAR(20)` | `NOT NULL`, `UNIQUE`                   |
| `telefone_medico`      | `VARCHAR(20)` | opcional                                |
| `email_medico`         | `VARCHAR(150)`| opcional                                |
| `especialidade_medico` | `VARCHAR(100)`| `NOT NULL`                              |
| `data_cadastro`        | `TIMESTAMPTZ` | `NOT NULL`, default `CURRENT_TIMESTAMP` |

### `consulta`

| Coluna              | Tipo           | Regras                                            |
|---------------------|----------------|---------------------------------------------------|
| `id_consulta`       | `BIGINT`       | PK, `GENERATED ALWAYS AS IDENTITY`                |
| `id_paciente`       | `BIGINT`       | FK → `paciente`, `NOT NULL`                       |
| `id_medico`         | `BIGINT`       | FK → `medico`, `NOT NULL`                         |
| `data_consulta`     | `DATE`         | `NOT NULL`                                        |
| `hora_consulta`     | `TIME`         | `NOT NULL`                                        |
| `motivo_consulta`   | `VARCHAR(255)` | opcional                                          |
| `diagnostico`        | `VARCHAR(255)` | opcional (preenchido após o atendimento)         |
| `observacoes`        | `TEXT`         | opcional, tamanho livre                          |
| `status_consulta`   | `VARCHAR(20)`  | `NOT NULL`, default `'AGENDADA'`, valor restrito  |
| `data_cadastro`     | `TIMESTAMPTZ`  | `NOT NULL`, default `CURRENT_TIMESTAMP`           |

Para a descrição campo a campo, com comentários e propósito de negócio, veja
o [Dicionário de Dados](03_dicionario_dados.md).

## 4. Integridade referencial

```sql
consulta.id_paciente → paciente.id_paciente   ON UPDATE CASCADE ON DELETE RESTRICT
consulta.id_medico   → medico.id_medico       ON UPDATE CASCADE ON DELETE RESTRICT
```

`ON DELETE RESTRICT` é uma escolha deliberada: consultas são registros
clínicos e não devem desaparecer (nem ser "arrastadas" para exclusão em
cascata) só porque alguém tentou apagar um paciente ou médico. Para
descontinuar um cadastro, o caminho correto é um mecanismo de
inativação lógica — ver [Melhorias Propostas](05_melhorias_propostas.md).

## 5. Restrições de unicidade de agenda

```sql
UNIQUE (id_medico,   data_consulta, hora_consulta)  -- 1 consulta por horário, por médico
UNIQUE (id_paciente, data_consulta, hora_consulta)  -- 1 consulta por horário, por paciente
```

Essas restrições impedem, no nível do banco (não apenas na aplicação),
que um médico ou paciente tenha dois compromissos simultâneos no mesmo
instante — a garantia mais forte possível de integridade de agenda.
