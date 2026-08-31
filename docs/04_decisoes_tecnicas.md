# Decisões Técnicas

Registro das principais decisões de modelagem e engenharia tomadas neste
projeto, com a justificativa de cada uma — no espírito de um ADR
(*Architecture Decision Record*) simplificado.

## Escolha do SGBD: PostgreSQL

O projeto foi implementado em **PostgreSQL** (14+). Motivos:

- Suporte completo e maduro a integridade referencial, `CHECK CONSTRAINT`,
  índices parciais/expressões e tipos ricos (`TIMESTAMPTZ`, `TEXT`
  sem limite artificial), o que permite expressar as regras de negócio
  **dentro do banco**, não apenas na aplicação.
- `GENERATED ALWAYS AS IDENTITY` (padrão SQL, substituto moderno de
  `SERIAL`) para geração de chaves primárias.
- Gratuito, open source, amplamente adotado no mercado — reduz atrito
  para quem for clonar e rodar este repositório.
- Ecossistema de ferramentas maduro (`psql`, `pg_dump`, extensões como
  `pgTAP` para testes), útil para evoluções futuras do projeto.

Como o próprio enunciado do estudo de caso já definia PostgreSQL, essa
escolha foi mantida; alternativas como MySQL/MariaDB atenderiam ao mesmo
modelo lógico, mas com menos recursos nativos de validação (`CHECK` só
passou a ser respeitado no MySQL a partir da versão 8.0.16, por exemplo).

## Schema dedicado (`clinica`) em vez de `public`

```sql
CREATE SCHEMA IF NOT EXISTS clinica;
```

Todas as tabelas vivem em `clinica`, não no schema `public` padrão.
Isso:

- Isola os objetos do domínio "clínica" de qualquer outro domínio que
  venha a coexistir no mesmo banco/servidor.
- Permite conceder privilégios (`GRANT`/`REVOKE`) por schema — base para,
  futuramente, ter papéis distintos (recepção, médico, administrador).
- É a prática recomendada pela própria documentação do PostgreSQL para
  bancos multiusuário/multi-domínio, em vez de usar `public` para tudo.

## Chaves primárias com `GENERATED ALWAYS AS IDENTITY`

Em vez de `SERIAL` (legado, baseado em sequence "solta") ou UUIDs
gerados na aplicação, optou-se pela sintaxe padrão SQL:2003
`GENERATED ALWAYS AS IDENTITY`. Vantagens sobre `SERIAL`:

- É o padrão recomendado pela própria comunidade PostgreSQL desde a
  versão 10.
- `GENERATED ALWAYS` impede que a aplicação insira um valor manual por
  engano (evitando colisão com a sequence interna) — só é contornável
  explicitamente com `OVERRIDING SYSTEM VALUE`, o que torna o
  comportamento acidental impossível.
- Sequences ficam atreladas à coluna (não a um objeto solto no schema),
  simplificando backup/restore e `DROP TABLE ... CASCADE`.

`BIGINT` (não `INT`) foi escolhido para as chaves para não impor um teto
de ~2,1 bilhões de registros — custo de armazenamento adicional
irrelevante frente à segurança de não precisar migrar o tipo no futuro.

## Integridade declarativa via `CONSTRAINT` nomeada

Toda constraint (PK, FK, `UNIQUE`, `CHECK`) tem nome explícito
(`pk_paciente`, `fk_consulta_medico`, `ck_consulta_status` etc.), em vez
de depender de nomes gerados automaticamente pelo PostgreSQL
(`paciente_pkey`, `consulta_id_paciente_fkey`, ...). Isso torna
mensagens de erro, migrações e `ALTER TABLE ... DROP CONSTRAINT`
previsíveis e legíveis, especialmente à medida que o schema cresce.

## `ON DELETE RESTRICT` / `ON UPDATE CASCADE` em `consulta`

Consultas são registros clínicos e não podem ser apagadas "de carona"
quando alguém exclui um paciente ou médico — por isso `ON DELETE
RESTRICT`: o banco recusa a exclusão enquanto existir consulta
associada, forçando uma decisão explícita (ex.: inativação lógica, ver
[Melhorias Propostas](05_melhorias_propostas.md)). Já `ON UPDATE CASCADE`
garante que, se o valor da chave primária de paciente/médico precisar
mudar (cenário raro, mas possível em migrações de dados), as referências
em `consulta` acompanham automaticamente, sem quebrar a integridade.

## `CHECK CONSTRAINT` para dados de domínio fechado

`sexo` e `status_consulta` usam `CHECK ... IN (...)` em vez de uma tabela
de domínio (lookup table) separada. Para o tamanho atual do projeto, isso
mantém o schema simples e ainda garante integridade **no banco** (não só
na aplicação). O trade-off dessa escolha — e quando vale migrar para
tabelas de domínio — está documentado em
[Melhorias Propostas](05_melhorias_propostas.md#normalizar-domínios-fechados-em-tabelas-de-apoio).

## Restrições de unicidade para evitar conflito de agenda

```sql
UNIQUE (id_medico,   data_consulta, hora_consulta)
UNIQUE (id_paciente, data_consulta, hora_consulta)
```

Impedem, em nível de banco, que médico ou paciente tenham dois
compromissos no mesmo instante. É uma garantia mais forte do que
qualquer validação feita só na aplicação, pois vale mesmo sob
concorrência (duas requisições simultâneas tentando ocupar o mesmo
horário).

## `TIMESTAMPTZ` para colunas de auditoria temporal

`data_cadastro` usa `TIMESTAMPTZ` (não `TIMESTAMP`), para que o
PostgreSQL armazene o instante em UTC internamente e converta para o
fuso da sessão na leitura — evitando ambiguidade quando a aplicação, o
banco e os usuários estiverem em fusos horários diferentes.

## `TEXT` para campos de conteúdo livre

`observacoes` usa `TEXT` em vez de `VARCHAR(N)`. No PostgreSQL, `TEXT` e
`VARCHAR` têm a mesma performance interna — a única diferença é o limite
de tamanho. Usar `TEXT` evita impor um teto arbitrário em um campo cuja
extensão real (anotações clínicas) não é previsível.

## Índices explícitos em colunas de chave estrangeira

Diferente da chave primária, o PostgreSQL **não** cria índice
automaticamente para colunas de chave estrangeira. Por isso
`idx_consulta_paciente` e `idx_consulta_medico` foram criados de forma
explícita — essenciais tanto para performance de `JOIN` quanto para
evitar varreduras completas de tabela ao verificar a integridade
referencial em exclusões na tabela pai.

## Nomenclatura

- `snake_case` em todo o schema (tabelas, colunas, constraints, índices).
- Nomes de constraints seguem o padrão `<tipo>_<tabela>[_<coluna(s)>]`
  (`pk_`, `fk_`, `uq_`, `ck_`).
- Nomes de índices seguem `idx_<tabela>_<coluna>`.
- Scripts numerados (`00_`, `01_`, ...) definem a ordem de execução —
  o mesmo princípio usado por ferramentas de migração (Flyway, golang-migrate).

## Reprodutibilidade do ambiente

O projeto inclui um `docker-compose.yml` que sobe um PostgreSQL limpo e
aplica automaticamente todo o schema e a massa de dados de exemplo na
primeira inicialização (`scripts/docker-init.sh`). Isso garante que
qualquer pessoa avaliando este portfólio consiga reproduzir o banco
completo com um único comando, sem precisar instalar PostgreSQL
localmente — ver [README](../README.md#-como-executar).

---

Veja também: [Modelo Conceitual](01_modelo_conceitual.md) ·
[Modelo Lógico](02_modelo_logico.md) ·
[Melhorias Propostas](05_melhorias_propostas.md)
