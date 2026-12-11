"""Fallback do DevOps Agent: analisa o diff do PR com a Lambda analyze_pr, sem Bedrock.

Uso: python local_review.py <arquivo_diff> "<titulo do PR>" > review.md
"""
import importlib.util
import json
import os
import sys

BASE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location(
    'analyze_pr_handler', os.path.join(BASE, 'lambdas', 'analyze_pr', 'handler.py'))
handler = importlib.util.module_from_spec(spec)
spec.loader.exec_module(handler)

diff = open(sys.argv[1], encoding='utf-8', errors='ignore').read()[:50000]
title = sys.argv[2] if len(sys.argv) > 2 else ''

event = {
    'actionGroup': 'pr-analyzer',
    'apiPath': '/analyze-pr',
    'requestBody': {'content': {'application/json': {'properties': [
        {'name': 'diff', 'value': diff},
        {'name': 'prTitle', 'value': title},
    ]}}},
}
result = json.loads(
    handler.lambda_handler(event, None)['response']['responseBody']['application/json']['body'])

icones = {'error': '🔴', 'warning': '🟡', 'info': '🔵'}
print('_Análise local (fallback): agente Bedrock não configurado ou indisponível._\n')
print(f"**Resumo:** {result['summary']}  ")
print(f"**Recomendação:** `{result['recommendation']}`\n")
if result['findings']:
    print('| Severidade | Tipo | Problema | Sugestão |')
    print('|---|---|---|---|')
    for f in result['findings']:
        print(f"| {icones.get(f['severity'], '')} {f['severity']} | {f['type']} | {f['message']} | {f['suggestion']} |")
else:
    print('Nenhum problema encontrado. ✅')
