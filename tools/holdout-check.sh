#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Run the private hold-out repository's own checks (its keys through the core loader, and its leak check
# against THIS tree) only when the owner gives access. Fails closed:
#   no SN_HOLDOUT_TOKEN and no SN_HOLDOUT_DIR  -> "hold-out check: NOT RUN", exit 3, nothing fetched
#   the private repository cannot be fetched -> "hold-out check: FAIL", exit 1
#   its tools/check.sh fails or is missing   -> "hold-out check: FAIL", exit 1
#   its tools/check.sh passes               -> "hold-out check: PASS", exit 0
# Prints only that one line: never a private entry, id, place, hint, count, path or the token. The token goes to
# git through the environment (not the command line) and is not passed to the private checks.
# Optional: SN_HOLDOUT_REPO (clone URL), SN_HOLDOUT_REF (branch or tag), SN_CORE_DIR (local core clone).
set -euo pipefail
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
REPO=${SN_HOLDOUT_REPO:-https://github.com/Ideolect/Securenetes-Holdout.git}
TOKEN=${SN_HOLDOUT_TOKEN:-}
DIR=${SN_HOLDOUT_DIR:-}
unset SN_HOLDOUT_TOKEN
if [ -z "$TOKEN" ] && [ -z "$DIR" ]; then
  echo 'hold-out check: NOT RUN (no SN_HOLDOUT_TOKEN or SN_HOLDOUT_DIR; public CI never has either)'
  exit 3
fi
WORK=$(mktemp -d "${TMPDIR:-/tmp}/sn-holdout.XXXXXX")
chmod 700 "$WORK"
trap 'rm -rf "$WORK"' EXIT INT TERM
if [ -z "$DIR" ]; then
  case "$REPO" in https://github.com/*) ;; *) echo 'hold-out check: FAIL (SN_HOLDOUT_REPO must be an https://github.com/ URL)'; exit 1 ;; esac
  auth=$(printf 'x-access-token:%s' "$TOKEN" | base64 | tr -d '\n')
  TOKEN=''
  ref=()
  [ -n "${SN_HOLDOUT_REF:-}" ] && ref=(--branch "$SN_HOLDOUT_REF")
  # Added after any git config already in the environment, for this one command only.
  n=${GIT_CONFIG_COUNT:-0}
  case "$n" in ''|*[!0-9]*) n=0 ;; esac
  if ! env GIT_TERMINAL_PROMPT=0 "GIT_CONFIG_COUNT=$((n + 1))" "GIT_CONFIG_KEY_$n=http.https://github.com/.extraheader" \
      "GIT_CONFIG_VALUE_$n=AUTHORIZATION: basic $auth" \
      git clone -q --depth 1 "${ref[@]}" "$REPO" "$WORK/holdout" >"$WORK/clone.log" 2>&1; then
    echo 'hold-out check: FAIL (the private repository could not be fetched with this token)'
    exit 1
  fi
  auth=''
  DIR="$WORK/holdout"
fi
[ -f "$DIR/tools/check.sh" ] || { echo 'hold-out check: FAIL (the private repository has no tools/check.sh)'; exit 1; }
core=()
[ -n "${SN_CORE_DIR:-}" ] && core=(--core "$SN_CORE_DIR")
if (cd "$WORK" && env -u SN_HOLDOUT_TOKEN bash "$DIR/tools/check.sh" --bench "$ROOT" "${core[@]}") >"$WORK/check.log" 2>&1; then
  echo 'hold-out check: PASS'
  exit 0
fi
echo 'hold-out check: FAIL (run tools/check.sh inside the private repository for the details)'
exit 1
