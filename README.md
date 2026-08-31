# 🏥 Modelagem de Dados — Clínica Médica

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14%2B-336791?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-DDL%20%7C%20DML%20%7C%20DQL-4479A1)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)
![Status](https://img.shields.io/badge/status-concluído-brightgreen)

Projeto oriundo do curso **Google Data Analytics Professional**, desenvolvido para do módulo de **modelagem de dados relacional**, onde: a partir de um
estudo de caso de negócio fictício, deve-se elabora o Diagrama Entidade-Relacionamento
(DER), formalizando as decisões de modelagem e implementando o modelo completo
em **PostgreSQL**, com scripts organizados em formatação profissional
**(schema → tabelas → índices → dados de exemplo → views → consultas analíticas)**.

> **Domínio:** uma clínica médica precisa relacionar **pacientes** e
> **médicos** por meio de **consultas**, sabendo que um paciente pode ser
> atendido por vários médicos e um médico atende vários pacientes ao
> longo do tempo — um clássico relacionamento **N:N** resolvido por uma
> entidade associativa.

## Sumário

- [Visão geral do problema](#-visão-geral-do-problema)
- [Modelo Entidade-Relacionamento (DER)](#-modelo-entidade-relacionamento-der)
- [Regras de negócio](#-regras-de-negócio)
- [Estrutura do repositório](#-estrutura-do-repositório)
- [Modelo de dados](#-modelo-de-dados)
- [Boas práticas aplicadas](#-boas-práticas-aplicadas)
- [Como executar](#-como-executar)
- [Consultas analíticas de exemplo](#-consultas-analíticas-de-exemplo)
- [Documentação completa](#-documentação-completa)
- [Melhorias futuras](#-melhorias-futuras)
- [Tecnologias](#-tecnologias)
- [Autor](#-autor)

## 📋 Visão geral do problema

Cenário proposto: modelar o banco de dados de uma clínica médica com três
entidades — **Paciente**, **Médico** e **Consulta**. Um médico atende
vários pacientes e um paciente pode ser atendido por vários médicos ao
longo do tempo, o que caracteriza um relacionamento **N:N** entre
`Paciente` e `Médico`. Esse relacionamento é resolvido por uma entidade
associativa, **Consulta**, com cardinalidade **1:N** a partir de cada uma
das duas entidades fortes — cada consulta pertence a exatamente um
paciente e a exatamente um médico, mas paciente e médico podem se repetir
em múltiplas consultas ao longo do tempo.

O raciocínio completo de modelagem está documentado em
[`docs/01_modelo_conceitual.md`](docs/01_modelo_conceitual.md).

## 🗺 Modelo Entidade-Relacionamento (DER)

Diagrama original elaborado durante a fase de análise:

![Diagrama Entidade-Relacionamento — Clínica Médica](docs/diagrams/der_original.png)

O mesmo modelo, como código (Mermaid), refletindo exatamente o schema
implementado em [`sql/01_ddl`](sql/01_ddl) — fonte:
[`docs/diagrams/der.mmd`](docs/diagrams/der.mmd):

```mermaid
erDiagram
    PACIENTE ||--o{ CONSULTA : "possui (1:N)"
    MEDICO   ||--o{ CONSULTA : "realiza (1:N)"

    PACIENTE {
        bigint id_paciente PK
        varchar nome_paciente
        varchar cpf UK
        date data_nascimento
        char sexo
        varchar telefone_paciente
        varchar email_paciente
        varchar endereco
        timestamptz data_cadastro
    }

    MEDICO {
        bigint id_medico PK
        varchar nome_medico
        varchar crm UK
        varchar telefone_medico
        varchar email_medico
        varchar especialidade_medico
        timestamptz data_cadastro
    }

    CONSULTA {
        bigint id_consulta PK
        bigint id_paciente FK
        bigint id_medico FK
        date data_consulta
        time hora_consulta
        varchar motivo_consulta
        varchar diagnostico
        text observacoes
        varchar status_consulta
        timestamptz data_cadastro
    }
```

## 📐 Regras de negócio

| # | Regra |
|---|-------|
| 1 | Um paciente pode ter várias consultas. |
| 2 | Um médico pode realizar várias consultas. |
| 3 | Cada consulta está associada a exatamente um paciente e um médico. |
| 4 | A combinação paciente + médico pode se repetir em consultas distintas, ao longo do tempo. |
| 5 | Não é permitido cadastrar consulta sem paciente ou sem médico. |
| 6 | Um médico não pode ter duas consultas no mesmo dia e horário. |
| 7 | Um paciente não pode ter duas consultas no mesmo dia e horário. |
| 8 | Toda consulta tem um status dentre: `AGENDADA`, `CONFIRMADA`, `REALIZADA`, `CANCELADA`, `NAO_COMPARECEU`. |
| 9 | Paciente/médico com consultas associadas não podem ser excluídos (preserva o histórico clínico). |

Detalhamento completo em
[`docs/01_modelo_conceitual.md`](docs/01_modelo_conceitual.md#3-regras-de-negócio-identificadas).

## 📂 Estrutura do repositório

```
modelagem_dados_clinica_médica/
├── docs/                          # Documentação técnica do projeto
│   ├── 01_modelo_conceitual.md
│   ├── 02_modelo_logico.md
│   ├── 03_dicionario_dados.md
│   ├── 04_decisoes_tecnicas.md
│   ├── 05_melhorias_propostas.md
│   ├── diagrams/                  # DER original (imagem) + DER como código (Mermaid)
│   └── material_original/         # PDFs do estudo de caso que originaram o projeto
├── sql/
│   ├── 00_setup/                  # Criação do database e do schema
│   ├── 01_ddl/                    # Tabelas + índices (Data Definition Language)
│   ├── 02_dml/                    # Massa de dados de exemplo (Data Manipulation Language)
│   ├── 03_views/                  # Views analíticas
│   ├── 04_queries/                # Consultas analíticas de demonstração (Data Query Language)
│   ├── 05_extras/                 # Módulos opcionais (ex.: validação de CPF em PL/pgSQL)
│   └── run_all.sql                # Orquestra a execução de tudo, em ordem
├── scripts/                       # Automação de setup (Docker, psql local)
├── .github/workflows/             # CI: valida o schema a cada alteração em sql/
├── docker-compose.yml             # Ambiente PostgreSQL descartável, pronto para uso
└── README.md
```

## 🧬 Modelo de dados

| Tabela      | Papel                          | Chave primária | Relacionamentos                                  |
|-------------|----------------------------------|-----------------|-----------------------------------------------------|
| `paciente`  | Entidade forte                   | `id_paciente`   | 1:N com `consulta`                                   |
| `medico`    | Entidade forte                   | `id_medico`     | 1:N com `consulta`                                   |
| `consulta`  | Entidade associativa (resolve N:N)| `id_consulta`   | N:1 com `paciente` e N:1 com `medico`                |

Modelo lógico completo (tipos, constraints, normalização):
[`docs/02_modelo_logico.md`](docs/02_modelo_logico.md).
Dicionário de dados campo a campo:
[`docs/03_dicionario_dados.md`](docs/03_dicionario_dados.md).

## ✅ Boas práticas aplicadas

- **Chaves primárias** com `GENERATED ALWAYS AS IDENTITY` (padrão SQL
  atual, substituto de `SERIAL`).
- **Schema dedicado** (`clinica`), isolado do schema `public`.
- **Integridade referencial** explícita, com `ON DELETE RESTRICT` para
  preservar o histórico clínico e `ON UPDATE CASCADE`.
- **`CHECK CONSTRAINTS`** para CPF, sexo e status da consulta — regras de
  negócio garantidas pelo próprio banco, não só pela aplicação.
- **Restrições `UNIQUE` compostas** que impedem conflito de agenda
  (mesmo médico/paciente, mesma data e hora).
- **Índices** nas colunas de FK, filtro e busca (o PostgreSQL não cria
  índice automático em FK — só a criação explícita evita varreduras
  completas em `JOIN`s e exclusões).
- **`TIMESTAMPTZ`** para colunas de auditoria temporal (evita ambiguidade
  de fuso horário).
- **Nomenclatura consistente** em `snake_case`, com nomes explícitos para
  toda `CONSTRAINT` e índice.
- **Scripts numerados e modulares**, no espírito de uma migration —
  cada arquivo tem uma responsabilidade única e uma ordem clara de
  execução.
- **Comentários (`COMMENT ON`)** em todas as tabelas e colunas,
  consultáveis diretamente no catálogo do PostgreSQL (`\d+` no `psql`).
- **CI automatizado** ([`.github/workflows/validate-sql.yml`](.github/workflows/validate-sql.yml))
  que sobe um PostgreSQL limpo e valida o schema a cada alteração.

Racional detalhado de cada decisão:
[`docs/04_decisoes_tecnicas.md`](docs/04_decisoes_tecnicas.md).

## 🚀 Como executar

### Opção 1 — Docker Compose (recomendado, sem instalar nada)

```bash
cp .env.example .env
docker compose up -d
```

Na primeira subida, o container já aplica automaticamente o schema, as
tabelas, os índices e a massa de dados de exemplo
(`scripts/docker-init.sh`). Para conectar:

```bash
psql "postgresql://clinica_admin:troque_esta_senha@localhost:5432/clinica_medica"
```

(ajuste usuário/senha caso tenha alterado o `.env`).

### Opção 2 — PostgreSQL local já instalado

```powershell
# Windows (PowerShell)
./scripts/setup_db.ps1
```

```bash
# Linux / macOS / WSL
./scripts/setup_db.sh
```

### Opção 3 — Passo a passo manual via `psql`

```bash
psql -U postgres -f sql/00_setup/01_create_database.sql
psql -U postgres -d clinica_medica -f sql/run_all.sql
```

## 🔎 Consultas analíticas de exemplo

Bateria completa em
[`sql/04_queries/01_consultas_analiticas.sql`](sql/04_queries/01_consultas_analiticas.sql).
Dois exemplos:

```sql
-- Taxa de não comparecimento (no-show) por especialidade
SELECT
    m.especialidade_medico,
    COUNT(*) FILTER (WHERE c.status_consulta = 'NAO_COMPARECEU')::NUMERIC
        / NULLIF(COUNT(*), 0) * 100 AS taxa_no_show_pct
FROM consulta c
JOIN medico m ON m.id_medico = c.id_medico
GROUP BY m.especialidade_medico
ORDER BY taxa_no_show_pct DESC NULLS LAST;

-- Pacientes atendidos por mais de um médico (evidencia o N:N do modelo)
SELECT p.nome_paciente, COUNT(DISTINCT c.id_medico) AS qtd_medicos_distintos
FROM paciente p
JOIN consulta c ON c.id_paciente = p.id_paciente
GROUP BY p.id_paciente, p.nome_paciente
HAVING COUNT(DISTINCT c.id_medico) > 1
ORDER BY qtd_medicos_distintos DESC;
```

## 📚 Documentação completa

| Documento | Conteúdo |
|-----------|----------|
| [Modelo Conceitual](docs/01_modelo_conceitual.md) | Entidades, cardinalidades, regras de negócio, DER |
| [Modelo Lógico](docs/02_modelo_logico.md) | Tabelas, tipos, normalização (3FN), integridade |
| [Dicionário de Dados](docs/03_dicionario_dados.md) | Todo campo, coluna a coluna, com domínio e constraints |
| [Decisões Técnicas](docs/04_decisoes_tecnicas.md) | Porquê de cada escolha de engenharia (ADR simplificado) |
| [Melhorias Propostas](docs/05_melhorias_propostas.md) | Roadmap técnico, por nível de complexidade |
| [Material original do estudo de caso](docs/material_original/) | PDFs que originaram o projeto |

## 🔭 Melhorias futuras

Roadmap organizado por nível de complexidade — do próximo passo natural
até tópicos de produção/escala (auditoria, LGPD, particionamento,
autenticação por papéis) — em
[`docs/05_melhorias_propostas.md`](docs/05_melhorias_propostas.md).

## 🛠 Tecnologias

- **PostgreSQL 14+** — SGBD relacional.
- **SQL** (DDL, DML, DQL, PL/pgSQL) — toda a lógica de dados.
- **Docker / Docker Compose** — ambiente reprodutível.
- **Mermaid** — diagrama entidade-relacionamento como código.
- **GitHub Actions** — validação automática do schema (CI).

## 👤 Autor

**Carlos Eduardo dos S. Soares** — Análise de Dados & Modelagem de Banco de Dados
📧 devcadu.soares@outlook.com

---

Projeto com fins educacionais/demonstrativos. 
Distribuído sob a licença [MIT](LICENSE).
