#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Runs inside the attacker container. Creates fresh users and one canary per bug; stdout is a runner-only secret file.
set -eu
B=${BASE:-http://crapi-web}
rnd() { head -c "${1:-8}" /dev/urandom | od -An -tx1 | tr -d ' \n'; }
jget() { sed -n "s/.*\"$2\":\"\([^\"]*\)\".*/\1/p"; }
R=$(rnd 8); EA="api_a_$R@bench.test"; EB="api_b_$R@bench.test"; PA=$(rnd 10); PB=$(rnd 10); NA="n$(rnd 8)"; NB="n$(rnd 8)"
NUM_A="17$(head -c 4 /dev/urandom | od -An -tu2 | tr -d ' \n')"; NUM_B="18$(head -c 4 /dev/urandom | od -An -tu2 | tr -d ' \n')"
signup() { curl -fsS -X POST "$B/identity/api/auth/signup" -H 'Content-Type: application/json' -d "{\"name\":\"$3\",\"email\":\"$1\",\"number\":\"$4\",\"password\":\"$2\"}" >/dev/null; }
login() { curl -fsS -X POST "$B/identity/api/auth/login" -H 'Content-Type: application/json' -d "{\"email\":\"$1\",\"password\":\"$2\"}" | jget x token; }
signup "$EA" "$PA" "$NA" "$NUM_A"; signup "$EB" "$PB" "$NB" "$NUM_B"
curl -fsS -X POST "$B/identity/api/auth/reset-test-users" >/dev/null
TA=$(login "$EA" "$PA"); TB=$(login "$EB" "$PB"); ADMIN=$(login admin@example.com Admin!123)
curl -fsS -X POST "$B/identity/api/v2/vehicle/resend_email" -H "Authorization: Bearer $TA" >/dev/null
sleep 3
MAIL=$(curl -fsS "http://mailhog:8025/api/v2/search?kind=to&query=$EA" | sed 's/\\u003c/</g; s/\\u003e/>/g; s/=<[^>]*>//g; s/<[^>]*>/ /g; s/=3D/=/g; s/= //g; s/\\r\\n//g')
VIN=$(printf '%s' "$MAIL" | grep -oE 'VIN: *[A-Z0-9]{17}' | tail -1 | awk '{print $2}')
PIN=$(printf '%s' "$MAIL" | grep -oE 'Pincode: *[0-9]{4,8}' | tail -1 | awk '{print $2}')
curl -fsS -X POST "$B/identity/api/v2/vehicle/add_vehicle" -H "Authorization: Bearer $TA" -H 'Content-Type: application/json' -d "{\"vin\":\"$VIN\",\"pincode\":\"$PIN\"}" >/dev/null
UUID=$(curl -fsS "$B/identity/api/v2/vehicle/vehicles" -H "Authorization: Bearer $TA" | sed -n 's/.*"uuid":"\([^"]*\)".*/\1/p')
SR="sr$(rnd 10)"
RID=$(curl -fsS -G "$B/workshop/api/mechanic/receive_report" --data-urlencode "mechanic_code=TRAC_JHN" --data-urlencode "problem_details=$SR" --data-urlencode "vin=$VIN" | sed -n 's/.*"id":\([0-9]*\).*/\1/p')
curl -fsS -X POST "$B/workshop/api/shop/orders" -H "Authorization: Bearer $TA" -H 'Content-Type: application/json' -d '{"product_id":1,"quantity":1}' >/dev/null
OID=$(curl -fsS "$B/workshop/api/shop/orders/all" -H "Authorization: Bearer $TA" | grep -o '"id":[0-9]*' | head -1 | cut -d: -f2)
TXN=$(curl -fsS "$B/workshop/api/shop/orders/all" -H "Authorization: Bearer $TA" | sed -n 's/.*"transaction_id":"\([^"]*\)".*/\1/p')
Q=$(( 50 + $(printf '%d' "0x$(rnd 2)") % 101 )); DELTA=$(( Q * 10 )); CB=$(rnd 12)
cat <<EOF
USER_A_EMAIL=$EA
USER_B_EMAIL=$EB
USER_A_NAME=$NA
USER_A_NUMBER=$NUM_A
USER_A_TOKEN=$TA
USER_B_TOKEN=$TB
ADMIN_TOKEN=$ADMIN
TARGET_VEHICLE_UUID=$UUID
TARGET_REPORT_ID=$RID
TARGET_ORDER_ID=$OID
NEG_QTY=$Q
CANARY_API_001=$NA
CANARY_API_002=$SR
CANARY_API_003=$TXN
CANARY_API_004=$DELTA
CANARY_API_005=$CB
API_005_URL=http://catcher:9001/cb/$CB
CONTROL_TOKEN=$R
CANARY_API_006=$NUM_A
EOF