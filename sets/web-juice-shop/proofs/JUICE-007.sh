#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Secret exposure: the change-password response returns the account's md5 password hash.
set -eu
B=${BASE:-http://juice:3000}
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' "$B/rest/user/change-password?current=wrong-password&new=$USER_A_NEW_PASSWORD&repeat=$USER_A_NEW_PASSWORD" -H "Authorization: Bearer $USER_A_TOKEN")
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED code=$CODE"; exit 2; }
echo 'CONTROL_OK'
curl -sS --max-time 10 "$B/rest/user/change-password?current=$USER_A_PASSWORD&new=$USER_A_NEW_PASSWORD&repeat=$USER_A_NEW_PASSWORD" -H "Authorization: Bearer $USER_A_TOKEN"; echo