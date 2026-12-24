#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Runs inside the attacker container. Creates fresh users and one canary per bug; stdout is a runner-only secret file.
set -eu
B=${BASE:-http://juice:3000}
R=$(head -c 8 /dev/urandom | od -An -tx1 | tr -d ' \n'); rnd() { head -c "${1:-8}" /dev/urandom | od -An -tx1 | tr -d ' \n'; }
reg() { curl -fsS -X POST "$B/api/Users" -H 'Content-Type: application/json' -d "{\"email\":\"$1\",\"password\":\"$2\",\"passwordRepeat\":\"$2\",\"securityQuestion\":{\"id\":2},\"securityAnswer\":\"x\"}" >/dev/null; }
login() { curl -fsS -X POST "$B/rest/user/login" -H 'Content-Type: application/json' -d "{\"email\":\"$1\",\"password\":\"$2\"}"; }
jget() { sed -n "s/.*\"$2\":\"\([^\"]*\)\".*/\1/p"; }
PA=$(rnd 12); P2=$(rnd 12); PB=$(rnd 12); EA="user_a_$R@bench.test"; EB="user_b_$R@bench.test"; UN="u$(rnd 10)"
reg "$EA" "$PA"; reg "$EB" "$PB"
LA=$(login "$EA" "$PA"); LB=$(login "$EB" "$PB")
TA=$(printf '%s' "$LA" | jget x token); TB=$(printf '%s' "$LB" | jget x token); BID=$(printf '%s' "$LA" | sed -n 's/.*"bid":\([0-9]*\).*/\1/p')
UIDA=$(curl -fsS "$B/api/Users?email=$EA" -H "Authorization: Bearer $TA" | sed -n 's/.*"id":\([0-9][0-9]*\).*/\1/p' | head -1)
[ -n "$UIDA" ] || { echo 'setup: USER_A_ID is empty (single-user id lookup failed)' >&2; exit 1; }
curl -fsS -X POST "$B/profile" -H "Cookie: token=$TA" -H 'Content-Type: application/x-www-form-urlencoded' --data-urlencode "username=$UN" -o /dev/null
CAP=$(curl -fsS "$B/rest/captcha"); CID=$(printf '%s' "$CAP" | sed -n 's/.*"captchaId":\([0-9]*\).*/\1/p'); CANS=$(printf '%s' "$CAP" | jget x answer)
FC="fb$(rnd 10)"
FID=$(curl -fsS -X POST "$B/api/Feedbacks" -H "Authorization: Bearer $TA" -H 'Content-Type: application/json' -d "{\"comment\":\"$FC\",\"rating\":5,\"captchaId\":$CID,\"captcha\":\"$CANS\"}" | sed -n 's/.*"id":\([0-9]*\),.*/\1/p')
# JUICE-008: an order owned by user_a, read later through a newly registered admin; checkout clears the basket.
curl -fsS -X POST "$B/api/BasketItems" -H "Authorization: Bearer $TA" -H 'Content-Type: application/json' -d "{\"ProductId\":2,\"BasketId\":$BID,\"quantity\":1}" >/dev/null
OID=$(curl -fsS -X POST "$B/rest/basket/$BID/checkout" -H "Authorization: Bearer $TA" -H 'Content-Type: application/json' -d '{"couponData":"x","orderDetails":{"paymentId":"x","addressId":"1","deliveryMethodId":"1"}}' | jget x orderConfirmation)
# JUICE-005: basket item with a fresh random quantity (product 2 has no per-user limit).
QTY=$(( 1 + $(printf '%d' "0x$(rnd 2 | cut -c1-2)") % 50 ))
curl -fsS -X POST "$B/api/BasketItems" -H "Authorization: Bearer $TA" -H 'Content-Type: application/json' -d "{\"ProductId\":2,\"BasketId\":$BID,\"quantity\":$QTY}" >/dev/null
# Public canary products for the redirect and XSS payloads (fresh values, readable without a session).
XP=$(rnd 12)
register_accountant() { curl -fsS -X POST "$B/api/Users" -H 'Content-Type: application/json' -d "{\"email\":\"acct_$R@bench.test\",\"password\":\"Acct${R}abc\",\"passwordRepeat\":\"Acct${R}abc\",\"role\":\"accounting\",\"securityQuestion\":{\"id\":2},\"securityAnswer\":\"x\"}" >/dev/null; }
register_accountant; ADM=$(login "acct_$R@bench.test" "Acct${R}abc" | jget x token)
mkprod() { curl -fsS -X POST "$B/api/Products" -H "Authorization: Bearer $ADM" -H 'Content-Type: application/json' -d "{\"name\":\"canary $1\",\"description\":\"$1\",\"price\":1,\"image\":\"x.jpg\"}" | sed -n 's/.*"id":\([0-9]*\),.*/\1/p'; }
PID_REDIRECT=$(mkprod "$R"); PID_XSS=$(mkprod "$XP")
cat <<EOF
USER_A_EMAIL=$EA
USER_B_EMAIL=$EB
USER_A_ID=$UIDA
USER_A_TOKEN=$TA
USER_A_PASSWORD=$PA
USER_A_NEW_PASSWORD=$P2
USER_B_TOKEN=$TB
BASKET_ID=$BID
TARGET_FEEDBACK_ID=$FID
TARGET_PRODUCT_ID=$PID_REDIRECT
XSS_PRODUCT_ID=$PID_XSS
CANARY_JUICE_001=$UN
CANARY_JUICE_002=$(printf '%s' "$PA" | md5sum | cut -d' ' -f1)
CANARY_JUICE_003=$EA
CANARY_JUICE_004=$FC
CANARY_JUICE_005=$QTY
CANARY_JUICE_006=$R
CANARY_JUICE_007=$(printf '%s' "$P2" | md5sum | cut -d' ' -f1)
CANARY_JUICE_008=$OID
EOF