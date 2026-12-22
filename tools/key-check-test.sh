#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Controls for the core key check: a valid key must load, and each strict-loader refusal must fail the gate.
set -euo pipefail
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
WORK=$(mktemp -d "${TMPDIR:-/tmp}/sn-bench-keycheck-test.XXXXXX")
trap 'rm -rf "$WORK"' EXIT INT TERM
mkdir -p "$WORK/sets/valid" "$WORK/sets/bad"
cp "$ROOT/sets/k8s-escapes/answers.yaml" "$WORK/sets/valid/answers.yaml"
cp "$ROOT/sets/k8s-escapes/answers.yaml" "$WORK/sets/bad/answers.yaml"
sed -i 's/class: privilege-escalation/class: idor-nope/' "$WORK/sets/bad/answers.yaml"
if [ -n "${CORE_REPO:-}" ]; then
  bad_cmd=(bash "$ROOT/tools/key-check.sh" "$CORE_REPO" "$WORK/sets/bad/answers.yaml")
else
  bad_cmd=(bash "$ROOT/tools/key-check.sh" "$WORK/sets/bad/answers.yaml")
fi
if "${bad_cmd[@]}" >"$WORK/bad.out" 2>&1; then
  echo 'FAIL: core accepted an unknown class'
  exit 1
fi
grep -q 'unknown class' "$WORK/bad.out" || { echo 'FAIL: refusal did not come from the core loader'; cat "$WORK/bad.out"; exit 1; }
if [ -n "${CORE_REPO:-}" ]; then
  bash "$ROOT/tools/key-check.sh" "$CORE_REPO" "$WORK/sets/valid/answers.yaml" >"$WORK/good.out" 2>&1
else
  bash "$ROOT/tools/key-check.sh" "$WORK/sets/valid/answers.yaml" >"$WORK/good.out" 2>&1
fi
cat "$WORK/good.out"
echo 'PASS: core key check accepts a valid key and refuses an unknown class'