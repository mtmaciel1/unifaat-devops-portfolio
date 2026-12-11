#!/bin/bash
# Roda o teste E2E: sobe os 2 serviços, testa o fluxo pedido -> notificação e derruba tudo
cd "$(dirname "$0")"

echo "=== Iniciando serviços ==="
docker compose up -d --build --wait || exit 1

echo "=== Verificando health checks ==="
curl -f http://localhost:3000/health || exit 1
echo
curl -f http://localhost:3001/health || exit 1
echo

echo "=== Rodando testes E2E ==="
API_URL=http://localhost:3000 \
NOTIFICATIONS_URL=http://localhost:3001 \
npx jest tests/ --runInBand
EXIT_CODE=$?

echo "=== Parando serviços ==="
docker compose down

exit $EXIT_CODE
