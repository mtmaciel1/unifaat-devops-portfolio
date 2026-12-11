# Game Day Report — TechNova

## Informações Gerais
- **Data:** 11/12/2026
- **Participante:** Matheus Maciel de Paula — RA 6325065
- **Ambiente:** Docker local (docker compose, `docker-compose.chaos.yml`)
- **Serviços testados:** technova-api, technova-notifications

## Resumo Executivo

| Hipótese | Resultado | RTO Medido | Meta |
|----------|-----------|------------|------|
| H1: Container Recovery | ✅ | 2s | < 30s |
| H2: Degradação Graceful | ✅ | N/A | API não falha |
| H3: Full System Recovery | ✅ | 3s | < 60s |

## Detalhes dos Experimentos

### H1 — Container Kill Recovery
- Restart policy: unless-stopped (com `init: true`)
- Docker health check interval: 5s
- Falha injetada: 02:26:44 (`pkill -9 node` dentro do container, simulando crash)
- Recuperado: 02:26:46 (HTTP 200)
- RTO medido: 2s
- Comportamento observado: o Docker reiniciou o container sozinho; logo após voltar ele aparecia como `Up 1 second (health: starting)` e já respondia 200.
- Observação: usei crash do processo em vez de `docker kill`, porque o Docker trata `docker kill` como parada manual e não aplica a restart policy.

### H2 — Degradação Graceful
- Com o technova-notifications parado, `POST /orders` retornou **HTTP 201** com `notificationSent: false` / `notification.sent: false`, sem erro 500.
- Após religar o serviço, um novo pedido voltou com `notification.sent: true`.
- Resiliência implementada: try/catch na chamada HTTP com timeout de 3s
- Pattern: circuit breaker simplificado (falha da dependência não derruba o pedido)

### H3 — Full System Recovery
- Kill: 02:27:10 (`docker compose kill` + `up -d`)
- Ordem de recuperação: technova-notifications (2s), depois technova-api (3s)
- Dependência entre serviços: a API sobe sozinha e funciona em modo degradado até notifications voltar
- RTO total: 3s

## Melhorias Identificadas

1. [ ] Reenviar notificações que falharam (fila/retry), hoje o pedido fica com `sent: false` para sempre
2. [ ] Limite de memória nos containers (ex.: 256 MB), seguindo o INC-001
3. [ ] Alertas automáticos quando o health check falhar, em vez de só depender do restart
4. [ ] Repetir os experimentos no ambiente AWS (EC2), não só local

## Lições Aprendidas

- A restart policy do Docker resolve crashes do processo em segundos, mas não age em paradas manuais (`docker kill`/`stop`).
- O try/catch na integração foi o que garantiu a degradação graceful: sem ele, a queda de notifications viraria erro 500 no pedido.
- Medir com script (horários + RTO automático) é mais confiável do que cronometrar na mão.
