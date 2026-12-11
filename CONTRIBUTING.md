# Como contribuir — TechNova

## Fluxo
1. Crie uma branch a partir da `main`: `feat/descricao`, `fix/descricao`, `docs/descricao`
2. Faça commits pequenos seguindo **Conventional Commits**
3. Rode lint e testes antes do push (`npm run lint` e `npm test` no serviço alterado)
4. Abra um Pull Request para a `main` usando o template
5. Aguarde os checks (CI, Conventional Commits, DevOps Agent Review) e a revisão do CODEOWNER

## Conventional Commits
Formato: `tipo(escopo): descrição`

| Tipo | Quando usar |
|------|-------------|
| feat | nova funcionalidade |
| fix | correção de bug |
| docs | documentação |
| test | testes |
| ci | pipelines (GitHub Actions) |
| chore | manutenção, dependências |
| refactor | mudança de código sem mudar comportamento |

Exemplos:
- `feat(chaos): adicionar script de game day`
- `docs(governance): criar CODEOWNERS e PR template`
- `ci(agent): workflow de review automático com Bedrock`

## Regras da `main`
- Sem push direto: tudo entra por Pull Request
- 1 aprovação obrigatória e conversas resolvidas
- Checks obrigatórios verdes antes do merge

## Padrões técnicos
- Docker: multi-stage, usuário non-root, `HEALTHCHECK`
- Terraform: tags `Name`, `Project`, `Environment`; nunca `0.0.0.0/0` em produção
- Testes: cobertura mínima de 80%
