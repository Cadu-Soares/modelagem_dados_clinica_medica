#!/usr/bin/env bash
# =============================================================
# Cria (se necessário) e popula o banco "clinica_medica" em uma
# instância local de PostgreSQL, usando o cliente psql.
#
# Alternativa ao Docker Compose para quem já tem PostgreSQL
# instalado localmente (Linux/macOS/WSL). Requer "psql" no PATH.
#
# Uso:
#   ./scripts/setup_db.sh [usuario] [host] [porta]
#
# Exemplo:
#   ./scripts/setup_db.sh postgres localhost 5432
# =============================================================
set -euo pipefail

PG_USER="${1:-postgres}"
PG_HOST="${2:-localhost}"
PG_PORT="${3:-5432}"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v psql >/dev/null 2>&1; then
    echo "psql não encontrado no PATH. Instale o PostgreSQL client ou use 'docker compose up -d'." >&2
    exit 1
fi

echo "== Criando o banco clinica_medica (ignora erro se já existir) =="
psql -U "$PG_USER" -h "$PG_HOST" -p "$PG_PORT" -d postgres -v ON_ERROR_STOP=0 \
    -f "$REPO_ROOT/sql/00_setup/01_create_database.sql" || true

echo "== Executando run_all.sql no banco clinica_medica =="
psql -U "$PG_USER" -h "$PG_HOST" -p "$PG_PORT" -d clinica_medica -v ON_ERROR_STOP=1 \
    -f "$REPO_ROOT/sql/run_all.sql"

echo "== Concluído. Conecte-se com: psql -U $PG_USER -h $PG_HOST -p $PG_PORT -d clinica_medica =="
