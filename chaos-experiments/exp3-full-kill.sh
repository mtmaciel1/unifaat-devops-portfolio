#!/bin/bash
# Experimento 3 — Full System Kill + Recovery
# Hipótese: o sistema completo volta em < 60 s.
cd "$(dirname "$0")"

INICIO=$(date +%s)
echo "Kill: $(date +%H:%M:%S)"
docker compose -f docker-compose.chaos.yml kill
docker compose -f docker-compose.chaos.yml up -d

API_OK=""; NOTIF_OK=""
while true; do
  API=$(curl -s -o /dev/null -w '%{http_code}' --max-time 2 http://localhost:3000/health)
  NOTIF=$(curl -s -o /dev/null -w '%{http_code}' --max-time 2 http://localhost:3001/health)
  AGORA=$(date +%s)
  echo "$(date +%H:%M:%S) | API: $API | Notifications: $NOTIF"
  [ "$API" = "200" ] && [ -z "$API_OK" ] && API_OK=$((AGORA - INICIO))
  [ "$NOTIF" = "200" ] && [ -z "$NOTIF_OK" ] && NOTIF_OK=$((AGORA - INICIO))
  if [ -n "$API_OK" ] && [ -n "$NOTIF_OK" ]; then
    echo "RECOVERED: $(date +%H:%M:%S)"
    break
  fi
  sleep 1
done
echo "API voltou em ${API_OK}s | Notifications voltou em ${NOTIF_OK}s"
echo "RTO total = $(( $(date +%s) - INICIO )) segundos (meta: < 60 s)"
