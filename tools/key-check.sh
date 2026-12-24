#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Check every public key with the core's own internal/bench loader at a pinned core commit. No second
# validator and no Go source live in this repository; the tiny runner is generated inside a temporary
# clone of the core and the core package does all validation. No target is started.
set -euo pipefail
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CORE_COMMIT=${CORE_COMMIT:-1be3cb9dd3157bcc3e1c559a29d2b8ab5692426b}
if [ "${1:-}" = "--" ]; then
  shift
  CORE_SOURCE=${CORE_REPO:-https://github.com/Ideolect/Securenetes.git}
elif [ "$#" -gt 0 ] && { [ -d "$1" ] || [[ "$1" == *://* ]]; }; then
  CORE_SOURCE=$1
  shift
else
  CORE_SOURCE=${CORE_REPO:-https://github.com/Ideolect/Securenetes.git}
fi
WORK=$(mktemp -d "${TMPDIR:-/tmp}/sn-bench-keycheck.XXXXXX")
trap 'rm -rf "$WORK"' EXIT INT TERM
# Only a remote is cloned without its files. A local checkout (CI's is shallow) cannot serve a partial clone: git
# would ask it for the missing objects again and again and never finish.
filter=()
[[ "$CORE_SOURCE" == *://* && "$CORE_SOURCE" != file://* ]] && filter=(--filter=blob:none)
git clone -q ${filter[@]+"${filter[@]}"} --no-checkout "$CORE_SOURCE" "$WORK/core"
git -C "$WORK/core" checkout -q --detach "$CORE_COMMIT"
actual=$(git -C "$WORK/core" rev-parse HEAD)
[ "$actual" = "$CORE_COMMIT" ] || { echo "FAIL: core checkout is $actual, expected $CORE_COMMIT"; exit 1; }
mkdir -p "$WORK/core/cmd/bench-keycheck"
cat > "$WORK/core/cmd/bench-keycheck/main.go" <<'GO'
package main

import (
	"fmt"
	"os"

	"github.com/mzpworkspace/securenetes/internal/bench"
)

func main() {
	failed := false
	for _, path := range os.Args[1:] {
		key, err := bench.LoadAnswers(path)
		if err != nil {
			fmt.Fprintf(os.Stderr, "FAIL: %v\n", err)
			failed = true
			continue
		}
		fmt.Printf("PASS: %s bugs=%d\n", key.Set, len(key.Bugs))
	}
	if failed {
		os.Exit(1)
	}
}
GO
if [ "$#" -gt 0 ]; then
  set -- "$@"
else
  set -- "$ROOT"/sets/*/answers.yaml
fi
[ -f "$1" ] || { echo 'FAIL: no answer keys found'; exit 1; }
echo "key check: core $CORE_COMMIT (internal/bench.LoadAnswers; no target started)"
(cd "$WORK/core" && go run ./cmd/bench-keycheck "$@")