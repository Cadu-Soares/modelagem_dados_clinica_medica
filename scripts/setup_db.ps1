<#
.SYNOPSIS
    Cria (se necessário) e popula o banco "clinica_medica" em uma
    instância local de PostgreSQL, usando o cliente psql.

.DESCRIPTION
    Alternativa ao Docker Compose para quem já tem PostgreSQL
    instalado localmente no Windows. Requer que "psql" esteja
    disponível no PATH (instalado junto do PostgreSQL ou via
    PostgreSQL command line tools).

.PARAMETER PgUser
    Usuário do PostgreSQL com permissão para criar bancos. Padrão: postgres.

.PARAMETER PgHost
    Host do servidor PostgreSQL. Padrão: localhost.

.PARAMETER PgPort
    Porta do servidor PostgreSQL. Padrão: 5432.

.EXAMPLE
    ./scripts/setup_db.ps1
    ./scripts/setup_db.ps1 -PgUser postgres -PgHost localhost -PgPort 5432
#>

param(
    [string]$PgUser = "postgres",
    [string]$PgHost = "localhost",
    [string]$PgPort = "5432"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

if (-not (Get-Command psql -ErrorAction SilentlyContinue)) {
    Write-Error "psql não encontrado no PATH. Instale o PostgreSQL (ou apenas o client) e tente novamente, ou use 'docker compose up -d'."
    exit 1
}

Write-Host "== Criando o banco clinica_medica (ignora erro se já existir) ==" -ForegroundColor Cyan
& psql -U $PgUser -h $PgHost -p $PgPort -d postgres -v ON_ERROR_STOP=0 -f "$RepoRoot/sql/00_setup/01_create_database.sql"

Write-Host "== Executando run_all.sql no banco clinica_medica ==" -ForegroundColor Cyan
& psql -U $PgUser -h $PgHost -p $PgPort -d clinica_medica -v ON_ERROR_STOP=1 -f "$RepoRoot/sql/run_all.sql"

Write-Host "== Concluído. Conecte-se com: psql -U $PgUser -h $PgHost -p $PgPort -d clinica_medica ==" -ForegroundColor Green
