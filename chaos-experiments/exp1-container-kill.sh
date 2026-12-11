#!/bin/bash
# Experimento 1 — Container Kill + Recovery
# Hipótese: o container volta sozinho em < 30 s pela restart policy (unless-stopped).
# O processo node é morto DE DENTRO do container (simula um crash). Um "docker kill"
# conta como parada manual e o Docker não aplicaria a restart policy.
cd "$(dirname "$0")"
URL=http://localhost:3001/health
SVC=technova-notifications

echo "Antes: $(curl -s -o /dev/null -w '%{http_code}' $URL)"
INICIO=$(date +%s)
echo "Falha injetada: $(date +%H:%M:%S)"
docker compose -f docker-compose.chaos.yml exec -T $SVC pkill -9 node

sleep 1
while true; do
  CODE=$(curl -s -o /dev/null -w '%{http_code}' --max-time 2 $URL)
  echo "$(date +%H:%M:%S) | HTTP $CODE"
  [ "$CODE" = "200" ] && break
  sleep 1
done
FIM=$(date +%s)
echo "Recuperado: $(date +%H:%M:%S)"
echo "RTO = $((FIM - INICIO)) segundos (meta: < 30 s)"
docker compose -f docker-compose.chaos.yml ps $SVC
