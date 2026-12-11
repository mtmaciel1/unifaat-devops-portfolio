# DevOps Agent — Design Document

## Visão Geral
Agente autônomo que governa o ciclo DevOps da TechNova via AWS Bedrock (DevOps Guardian).

## Arquitetura

    GitHub Event → GitHub Actions → Bedrock Agent → Action Groups (Lambda) → Response
                                          ↕
                                  Knowledge Base (S3 + Embeddings)

Se o agente Bedrock não estiver configurado ou não responder, o workflow usa a
**análise local** (`local_review.py`, que reaproveita a Lambda `analyze_pr`) e comenta no PR do mesmo jeito.

## Action Groups

| Nome | Lambda | Trigger | Output |
|------|--------|---------|--------|
| PR Analyzer | analyze_pr | PR opened/updated | Comentário no PR |
| Drift Detector | detect_drift | Schedule/PR com label infra | Report no PR |
| Runbook Generator | generate_runbook | Issue com label runbook-needed | Commit no repo |

Contrato dos 3 endpoints: `schemas/api-schema.yaml` (OpenAPI 3.0).

## Knowledge Base
- **Fonte:** S3 bucket com os documentos de `knowledge-base/`
- **Conteúdo:** padrões de arquitetura, histórico de incidentes, políticas de deploy
- **Embedding:** Amazon Titan Text Embeddings v2
- **Vector Store:** OpenSearch Serverless

## Modelo
- **Foundation Model:** Claude 3 Haiku (rápido e econômico para code review)
- **Fallback:** análise regex local se o Bedrock estiver indisponível

## Permissões (Learner Lab)
- **Resource role:** LabRole (`arn:aws:iam::<ACCOUNT_ID>:role/LabRole`), sem criar IAM
- Credenciais temporárias da sessão do Lab nos secrets do GitHub (expiram a cada sessão)

## Decisões de Design
1. Lambdas separadas por action group (responsabilidade única)
2. Fallback local para não bloquear pipelines se a AWS falhar
3. Truncar diffs > 50KB para respeitar limites de contexto
4. Conventional commits verificados no título do PR
5. Testes locais (`test_local.py`) validam as 3 Lambdas sem precisar de AWS
