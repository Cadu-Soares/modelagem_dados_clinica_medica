#!/bin/sh
# =========================================================
# Executado automaticamente pela imagem oficial do PostgreSQL
# na primeira inicialização do container (docker-entrypoint-initdb.d).
#
# Aplica, em ordem, o schema, as tabelas, os índices, os
# comentários, os dados de exemplo e as views do projeto.
# A criação do DATABASE em si (sql/00_setup/01_create_database.sql)
# é dispensada aqui porque a imagem já cria o banco a partir
# da variável POSTGRES_DB.
# =========================================================
set -e

SQL_DIR="/docker-entrypoint-initdb.d/sql"

run_file() {
    echo ">> Executando $1"
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f "$1"
}

run_dir() {
    for f in "$SQL_DIR/$1"/*.sql; do
        [ -e "$f" ] || continue
        run_file "$f"
    done
}

run_file "$SQL_DIR/00_setup/02_create_schema.sql"
run_dir "01_ddl"
run_dir "02_dml"
run_dir "03_views"

echo ">> Banco clinica_medica inicializado com sucesso."
