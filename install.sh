#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

echo "Carregando imagem Docker..."
gzip -dc uptime-kuma-image.tar.gz | docker load

echo "Iniciando Uptime Kuma..."
docker compose up -d

echo "Instalacao concluida."
echo "Acesse http://IP_DO_SERVIDOR:3022"
