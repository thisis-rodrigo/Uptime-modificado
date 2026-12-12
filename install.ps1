$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

docker load -i uptime-kuma-image.tar.gz
if ($LASTEXITCODE -ne 0) { exit 1 }

docker compose up -d
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "Acesse http://localhost:3022"
