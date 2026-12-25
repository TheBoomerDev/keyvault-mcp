#!/usr/bin/env bash
# Gate de contrato: OpenAPI válido + coherencia mínima docs↔contrato.
set -euo pipefail
cd "$(dirname "$0")/.."

npx --yes @redocly/cli lint openapi.yaml

fail=0
for pat in 'claims/{code}/redeem' 'visible_to_me=true'; do
  if grep -rn --include='*.md' --include='*.yaml' --exclude-dir=reviews --exclude='REVIEW_SYNTHESIS.md' -- "$pat" . >/tmp/keyvault_grep.out 2>&1; then
    echo "FAIL: patrón prohibido encontrado: $pat"
    cat /tmp/keyvault_grep.out
    fail=1
  fi
done

# El campo idempotency_key no va en el body de request_execution (viaja en header Idempotency-Key).
if grep -n '"idempotency_key"' docs/MCP_API_DOCS.md >/tmp/keyvault_grep.out 2>&1; then
  echo "FAIL: idempotency_key en el ejemplo de body"
  cat /tmp/keyvault_grep.out
  fail=1
fi

# Toda ruta SaaS exclusiva debe llevar su marcador de despliegue.
python3 - <<'PY'
import re, sys
t = open('openapi.yaml', encoding='utf-8').read()
missing = []
for m in re.finditer(r'^  (/v1/[^:]+):\n((?:    .*\n|\n)*)', t, re.M):
    path, body = m.group(1), m.group(2)
    if 'x-keyvault-deployment: saas-only' in body:
        continue
    if re.search(r'/agents/(claims|invitations|enroll)|/wallet', path):
        missing.append(path)
if missing:
    print('FAIL: rutas SaaS sin marcador saas-only:', missing)
    sys.exit(1)
PY

if [ "$fail" -ne 0 ]; then
  exit 1
fi
echo "OK: contrato y coherencia mínima"
