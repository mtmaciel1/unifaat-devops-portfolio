#!/bin/bash
# Experimento 2 — Degradação Graceful (notifications fora do ar)
# Hipótese: a API continua criando pedidos (201) com notification.sent = false, sem erro 500.
cd "$(dirname "$0")"

echo "Parando technova-notifications: $(date +%H:%M:%S)"
docker compose -f docker-compose.chaos.yml stop technova-notifications

echo "Criando pedido com notifications fora do ar..."
curl -s -w '\nHTTP %{http_code}\n' -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"product":"Teste Resilience","quantity":1}'

echo "Restaurando technova-notifications: $(date +%H:%M:%S)"
docker compose -f docker-compose.chaos.yml start technova-notifications
sleep 8

echo "Criando pedido com notifications de volta..."
curl -s -w '\nHTTP %{http_code}\n' -X POST http://localhost:3000/orders \
  -H "Content-Type: application/json" \
  -d '{"product":"Teste Recuperado","quantity":1}'
