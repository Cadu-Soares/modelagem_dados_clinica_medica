# Modelo Conceitual

## 1. Cenário de negócio

A clínica médica precisa manter o cadastro de **pacientes** e **médicos** e
registrar os **atendimentos** (consultas) realizados entre eles.

Regra central do negócio, definida no estudo de caso:

> Um médico atende vários pacientes, e um paciente pode ser atendido por
> vários médicos diferentes ao longo do tempo.

Isso caracteriza um relacionamento **N:N** entre `Paciente` e `Médico`, que
o PostgreSQL (como a maioria dos SGBDs relacionais) não representa
diretamente — é necessário decompô-lo por meio de uma **entidade
associativa**. O próprio enunciado do problema já indica seu nome natural:
**Consulta**.

## 2. Entidades e cardinalidades

| Entidade    | Papel                         | Cardinalidade com Consulta  |
|-------------|-------------------------------|-----------------------------|
| `Paciente`  | Entidade forte                | 1 : N                       |
| `Médico`    | Entidade forte                | 1 : N                       |
| `Consulta`  | Entidade associativa (fraca)  | —                           |

```
PACIENTE 1 ────< N  CONSULTA  N >──── 1 MÉDICO
```

- Um **paciente** pode ter **várias consultas**, mas cada consulta pertence
  a exatamente **um** paciente (1:N).
- Um **médico** pode realizar **várias consultas**, mas cada consulta é
  realizada por exatamente **um** médico (1:N).
- A combinação `(paciente, médico)` pode se repetir **em datas/horários
  diferentes** — é isso que permite que um paciente seja atendido pelo
  mesmo médico mais de uma vez ao longo do tempo, e por médicos diferentes
  em consultas distintas. O relacionamento N:N original entre `Paciente` e
  `Médico` fica, assim, integralmente representado pelas linhas da tabela
  `Consulta`.

## 3. Regras de negócio identificadas

1. Um paciente pode ter várias consultas.
2. Um médico pode realizar várias consultas.
3. Cada consulta está associada a exatamente um paciente e a exatamente um
   médico.
4. A combinação de paciente e médico pode ocorrer em várias consultas ao
   longo do tempo (não há limite de reatendimentos).
5. Não é permitido cadastrar uma consulta sem paciente ou sem médico
   (chaves estrangeiras `NOT NULL`).
6. Um mesmo médico não pode ter duas consultas na mesma data e horário
   (agenda sem conflito).
7. Um mesmo paciente não pode ter duas consultas na mesma data e horário.
8. Toda consulta possui uma situação (`status_consulta`) dentro de um
   conjunto fechado de valores: `AGENDADA`, `CONFIRMADA`, `REALIZADA`,
   `CANCELADA`, `NAO_COMPARECEU`.
9. Paciente e médico não podem ser excluídos enquanto possuírem consultas
   associadas — o histórico clínico é preservado (`ON DELETE RESTRICT`).

## 4. Diagrama Entidade-Relacionamento (DER)

O DER completo, com atributos, tipos, chaves e legenda, está em
[`diagrams/der_original.png`](diagrams/der_original.png) (versão visual
original elaborada no estudo de caso) e em
[`diagrams/der.mmd`](diagrams/der.mmd) (mesmo diagrama em Mermaid,
renderizado nativamente pelo GitHub — ver [README](../README.md#-modelo-entidade-relacionamento-der)).

## 5. Por que `Consulta` é a entidade certa para resolver o N:N

Uma alternativa ingênua seria criar uma tabela puramente associativa
`paciente_medico (id_paciente, id_medico)`, sem atributos próprios. Ela
funcionaria para representar "quem já foi atendido por quem", mas seria
insuficiente para o negócio: uma clínica precisa saber **quando** cada
atendimento ocorreu, **por que motivo**, **qual o diagnóstico** e **qual o
status** de cada evento — inclusive permitindo múltiplos atendimentos entre
o mesmo par paciente/médico.

Por isso a entidade associativa carrega atributos próprios do
acontecimento (`data_consulta`, `hora_consulta`, `motivo_consulta`,
`diagnostico`, `observacoes`, `status_consulta`) e tem chave primária
própria (`id_consulta`), em vez de depender de uma chave composta
`(id_paciente, id_medico)` — o que impediria múltiplas consultas para o
mesmo par. Essa é a decomposição correta do relacionamento N:N: cada
consulta é um **evento**, não apenas uma associação estática.

Veja também: [Modelo Lógico](02_modelo_logico.md) ·
[Dicionário de Dados](03_dicionario_dados.md) ·
[Decisões Técnicas](04_decisoes_tecnicas.md)
