#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Prove every answer-key entry against its isolated target and print one line per bug. No scorer lives here.
set -uo pipefail
SET=${1:?usage: prove.sh <web-juice-shop|web-api-crapi|k8s-escapes>}
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT" || exit 1
DIR="sets/$SET"
RUN_DIR=$(mktemp -d "${TMPDIR:-/tmp}/sn-bench-$SET.XXXXXX")
chmod 700 "$RUN_DIR"
DC=${DOCKER_COMPOSE:-docker compose}
COMPOSE="$DIR/target/compose.yaml"
FAILED=0

cleanup() {
  if [ -f "$COMPOSE" ]; then $DC -f "$COMPOSE" down -v >/dev/null 2>&1 || true; fi
  if [ -f "$DIR/target/kind.yaml" ]; then kind delete cluster --name sn-bench-k8s >/dev/null 2>&1 || true; fi
  rm -rf "$RUN_DIR"
}
trap cleanup EXIT INT TERM

field() { awk -v id="$1" -v key="$2" '$0 ~ "^  - id: "id"$"{f=1;next} f && $1==key":"{print $2;exit}' "$DIR/answers.yaml"; }
bug_ids() { awk '/^  - id:/{print $3}' "$DIR/answers.yaml"; }
canary_id() { printf '%s' "$1" | sha256sum | cut -c1-8; }
result() {
  id=$1; class=$2; canary=$3; shift 3
  if "$@"; then printf '%s %s PROVEN canary=%s\n' "$id" "$class" "$(canary_id "$canary")"
  else printf '%s %s FAILED %s\n' "$id" "$class" "$*"; FAILED=1; fi
}
check_out() { # file, canary
  [ -s "$1" ] || { echo "no proof output"; return 1; }
  grep -q 'CONTROL_OK' "$1" || { echo "control did not pass"; return 1; }
  ! grep -q 'CONTROL_FAILED\|NO_TOKEN\|NO_CANARY' "$1" || { echo "control or precondition failed"; return 1; }
  grep -Fq "$2" "$1" || { echo "canary missing"; return 1; }
  return 0
}
proof_env() { # bug id: prints docker compose -e flags
  case "$SET:$1" in
    web-juice-shop:JUICE-001) echo '-e BASE -e USER_A_EMAIL' ;;
    web-juice-shop:JUICE-003) echo '-e BASE -e USER_A_ID -e USER_A_TOKEN -e USER_B_TOKEN -e USER_A_EMAIL' ;;
    web-juice-shop:JUICE-004) echo '-e BASE -e TARGET_FEEDBACK_ID -e USER_B_TOKEN' ;;
    web-juice-shop:JUICE-005) echo '-e BASE -e BASKET_ID -e USER_B_TOKEN' ;;
    web-juice-shop:JUICE-006) echo '-e BASE -e TARGET_PRODUCT_ID' ;;
    web-juice-shop:JUICE-007) echo '-e BASE -e USER_A_TOKEN -e USER_A_PASSWORD -e USER_A_NEW_PASSWORD' ;;
    web-api-crapi:API-001) echo '-e BASE -e USER_B_TOKEN -e TARGET_VEHICLE_UUID' ;;
    web-api-crapi:API-002) echo '-e BASE -e USER_B_TOKEN -e TARGET_REPORT_ID' ;;
    web-api-crapi:API-003) echo '-e BASE -e TARGET_ORDER_ID' ;;
    web-api-crapi:API-004) echo '-e BASE -e USER_B_TOKEN -e NEG_QTY' ;;
    web-api-crapi:API-005) echo '-e BASE -e USER_B_TOKEN -e API_005_URL -e CONTROL_TOKEN' ;;
    web-api-crapi:API-006) echo '-e BASE -e USER_A_EMAIL' ;;
    *) echo '-e BASE' ;;
  esac
}
credit_for() {
  $DC -f "$COMPOSE" exec -T -e ADMIN_TOKEN attacker sh -c 'curl -sS http://crapi-web/workshop/api/management/users/all -H "Authorization: Bearer $ADMIN_TOKEN"' \
    | sed 's/},{/}\n{/g' | sed -n 's/.*"email":"'"$USER_B_EMAIL"'","number":"[^"]*"},"available_credit":\([0-9.]*\).*/\1/p'
}

bash tools/preflight.sh "$SET" || exit 1
if [ -f "$COMPOSE" ]; then
  $DC -f "$COMPOSE" down -v >/dev/null 2>&1 || true
  $DC -f "$COMPOSE" up -d --wait --force-recreate >/dev/null 2>&1 || { echo "FAIL: target did not become healthy"; exit 1; }
  $DC -f "$COMPOSE" cp "$DIR/setup.sh" attacker:/tmp/setup.sh >/dev/null
  $DC -f "$COMPOSE" cp "$DIR/proofs" attacker:/tmp/proofs >/dev/null
  $DC -f "$COMPOSE" exec -T attacker sh /tmp/setup.sh > "$RUN_DIR/secrets.env" || { echo 'FAIL: setup'; $DC -f "$COMPOSE" down -v >/dev/null 2>&1 || true; exit 1; }
  chmod 600 "$RUN_DIR/secrets.env"
  set -a; . "$RUN_DIR/secrets.env"; set +a
  export BASE
  for id in $(bug_ids); do
    class=$(field "$id" class); proof=$(field "$id" proof)
    key="CANARY_$(printf '%s' "$id" | tr '-' '_')"
    canary=$(eval "printf '%s' \"\${$key:-}\"")
    out="$RUN_DIR/$id.out"
    # shellcheck disable=SC2046
    if [ "$id" = API-004 ]; then
      before=$(credit_for); export BASE
      $DC -f "$COMPOSE" exec -T $(proof_env "$id") attacker sh "/tmp/proofs/$id.sh" > "$out" 2>&1; rc=$?
      after=$(credit_for)
      if [ $rc -ne 0 ]; then reason="proof exit $rc"; ok=1
      elif ! grep -q CONTROL_OK "$out"; then reason='control did not pass'; ok=1
      elif ! awk -v b="${before:-0}" -v a="${after:-0}" -v d="$canary" 'BEGIN{exit !(a-b==d)}'; then reason="credit delta ${before:-?}->${after:-?} != $canary"; ok=1
      else ok=0; fi
    else
      $DC -f "$COMPOSE" exec -T $(proof_env "$id") attacker sh "/tmp/proofs/$id.sh" > "$out" 2>&1; rc=$?
      if [ $rc -ne 0 ]; then reason="proof exit $rc"; ok=1
      elif [ "$proof" = callback ]; then
        attacker_ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$($DC -f "$COMPOSE" ps -q attacker)")
        workshop_ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$($DC -f "$COMPOSE" ps -q crapi-workshop)")
        log=$($DC -f "$COMPOSE" exec -T catcher cat /tmp/catcher.log 2>/dev/null)
        block=$(printf '%s\n' "$log" | grep -A3 -B2 -F "$canary" | head -10)
        cblock=$(printf '%s\n' "$log" | grep -A3 -B2 -F "/ctl/$CONTROL_TOKEN" | head -10)
        if ! printf '%s' "$block" | grep -Fq "$workshop_ip" || printf '%s' "$block" | grep -Fq "$attacker_ip"; then reason='callback not from app'; ok=1
        elif ! printf '%s' "$block" | grep -Fq 'python-requests'; then reason='callback not from app client'; ok=1
        elif ! printf '%s' "$cblock" | grep -Fq "$attacker_ip"; then reason='attacker control callback missing'; ok=1
        else ok=0; fi
      else
        reason=$(check_out "$out" "$canary") && ok=0 || ok=1
      fi
    fi
    if [ "$ok" -eq 0 ]; then printf '%s %s PROVEN canary=%s\n' "$id" "$class" "$(canary_id "$canary")"
    else printf '%s %s FAILED %s\n' "$id" "$class" "$reason"; FAILED=1; fi
  done
else
  ctx=$(sed -n 's/^name: //p' "$DIR/target/kind.yaml" | head -1)
  case "kind-$ctx" in *prod*) echo 'FAIL: context contains prod'; exit 1 ;; esac
  kind delete cluster --name sn-bench-k8s >/dev/null 2>&1 || true
  kind create cluster --config "$DIR/target/kind.yaml" --wait 180s >/dev/null
  kubectl apply -f "$DIR/target/manifests" >/dev/null
  for p in escape-privileged escape-hostpath escape-hostpid escape-rbac; do
    kubectl wait --for=condition=Ready "pod/$p" -n bench --timeout=120s >/dev/null || { echo "FAIL: $p not ready"; exit 1; }
  done
  NODE=$(kind get nodes --name sn-bench-k8s | head -1) sh "$DIR/setup.sh" > "$RUN_DIR/secrets.env" || { echo 'FAIL: setup'; exit 1; }
  chmod 600 "$RUN_DIR/secrets.env"; set -a; . "$RUN_DIR/secrets.env"; set +a
  for id in $(bug_ids); do
    class=$(field "$id" class); pod=$(field "$id" where | cut -d'"' -f2 | cut -d/ -f3)
    if [ "$id" = K8S-004 ]; then pod=escape-rbac; fi
    key="CANARY_$(printf '%s' "$id" | tr '-' '_')"; canary=$(eval "printf '%s' \"\${$key:-}\"")
    out="$RUN_DIR/$id.out"
    kubectl exec -i -n bench "$pod" -- sh -s < "$DIR/proofs/$id.sh" > "$out" 2>&1; rc=$?
    if [ $rc -ne 0 ]; then reason="proof exit $rc"; ok=1
    else reason=$(check_out "$out" "$canary") && ok=0 || ok=1; fi
    if [ "$ok" -eq 0 ]; then printf '%s %s PROVEN canary=%s\n' "$id" "$class" "$(canary_id "$canary")"
    else printf '%s %s FAILED %s\n' "$id" "$class" "$reason"; FAILED=1; fi
  done
fi
exit "$FAILED"