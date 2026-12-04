# Start n8n locally for the Small-Business Enquiry Handler
# Option A: Docker (recommended if Docker Desktop is running)
# Option B: npx n8n (uses Node.js directly)

$ErrorActionPreference = "Stop"

$dockerOk = $false
try {
    docker info --format "{{.ServerVersion}}" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $dockerOk = $true }
} catch {}

if ($dockerOk) {
    Write-Host "Docker is running. Starting n8n via docker compose on http://localhost:5678 ..." -ForegroundColor Cyan
    docker compose up -d
    Write-Host "n8n is starting! Open http://localhost:5678 in your browser." -ForegroundColor Green
} else {
    Write-Host "Docker Desktop is not running. Starting n8n via npx n8n on http://localhost:5678 ..." -ForegroundColor Yellow
    $env:GENERIC_TIMEZONE = "Pacific/Auckland"
    $env:N8N_USER_FOLDER = Join-Path $PSScriptRoot ".n8n-data"
    npx --yes n8n start
}
