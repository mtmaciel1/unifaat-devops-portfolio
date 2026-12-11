"""Teste local das 3 Lambda functions (sem AWS)."""
import importlib.util
import json
import os
import sys

BASE = os.path.dirname(os.path.abspath(__file__))


def load_handler(name):
    """Carrega lambdas/<name>/handler.py (os 3 arquivos têm o mesmo nome)."""
    path = os.path.join(BASE, 'lambdas', name, 'handler.py')
    spec = importlib.util.spec_from_file_location(f'{name}_handler', path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def make_event(action_group, api_path, params):
    return {
        'actionGroup': action_group,
        'apiPath': api_path,
        'httpMethod': 'POST',
        'requestBody': {
            'content': {
                'application/json': {
                    'properties': [{'name': k, 'value': v} for k, v in params.items()]
                }
            }
        }
    }


def body_of(result):
    return json.loads(result['response']['responseBody']['application/json']['body'])


falhas = 0


def check(condicao, descricao):
    global falhas
    print(f"  {'OK  ' if condicao else 'FALHOU'} {descricao}")
    if not condicao:
        falhas += 1


# Teste 1: Analyze PR com problemas
print('=== Teste 1: Analyze PR (diff com problemas) ===')
analyze = load_handler('analyze_pr')
event = make_event('pr-analyzer', '/analyze-pr', {
    'prNumber': '1',
    'repoName': 'test/repo',
    'diff': 'password = "admin123"\nFROM node:latest',
    'prTitle': 'update stuff'
})
body = body_of(analyze.lambda_handler(event, None))
print(f"  Findings: {len(body['findings'])} | Risco: {body['riskLevel']} | Recomendação: {body['recommendation']}")
for f in body['findings']:
    print(f"    [{f['severity']}] {f['message']}")
check(body['riskLevel'] == 'high', 'senha hardcoded gera risco alto')
check(body['recommendation'] == 'request_changes', 'recomenda pedir mudanças')
check(any(f['type'] == 'style' for f in body['findings']), 'título fora de conventional commits é apontado')
print()

# Teste 2: Analyze PR limpo
print('=== Teste 2: Analyze PR (diff limpo) ===')
event = make_event('pr-analyzer', '/analyze-pr', {
    'diff': 'const PORT = process.env.PORT || 3001;',
    'prTitle': 'feat(notifications): adicionar endpoint de listagem'
})
body = body_of(analyze.lambda_handler(event, None))
print(f"  Findings: {len(body['findings'])} | Risco: {body['riskLevel']} | Recomendação: {body['recommendation']}")
check(body['riskLevel'] == 'low' and body['recommendation'] == 'approve', 'PR limpo é aprovado')
print()

# Teste 3: Detect Drift
print('=== Teste 3: Detect Drift ===')
drift = load_handler('detect_drift')
event = make_event('drift-detector', '/detect-drift', {
    'terraformDir': 'terraform/notifications',
    'environment': 'staging'
})
body = body_of(drift.lambda_handler(event, None))
for r in body['driftedResources']:
    print(f"  {r['resourceType']}.{r['resourceName']} → {r['attribute']}: esperado {r['expected']}, real {r['actual']}")
check(body['hasDrift'] is True, 'drift detectado')
check(len(body['remediationSteps']) > 0, 'traz passos de remediação')
print()

# Teste 4: Generate Runbook
print('=== Teste 4: Generate Runbook ===')
runbook = load_handler('generate_runbook')
event = make_event('runbook-generator', '/generate-runbook', {
    'scenario': 'technova-notifications fora do ar',
    'severity': 'high',
    'affectedServices': 'technova-notifications'
})
body = body_of(runbook.lambda_handler(event, None))
print(f"  {body['title']} | severidade: {body['severity']} | {len(body['steps'])} passos")
for s in body['steps']:
    print(f"    {s['order']}. {s['action']}: {s['command']}")
check(len(body['steps']) == 4, 'runbook com 4 passos')
check(body['severity'] == 'high', 'severidade preservada')
print()

if falhas:
    print(f'❌ {falhas} verificação(ões) falharam')
    sys.exit(1)
print('✅ Testes locais OK!')
