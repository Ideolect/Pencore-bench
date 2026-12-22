#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Refuse a target before it starts: digest-only images, internal network, no published ports, no prod context.
set -euo pipefail
set_name=${1:?usage: preflight.sh <set>}
dir="sets/$set_name/target"
fail=0
while IFS= read -r line; do
  case "$line" in
    *image:*'@sha256:'*) ;;
    *image:*) echo "FAIL: image not pinned by digest: $line"; fail=1 ;;
  esac
done < <(grep -Rh 'image:' "$dir" 2>/dev/null || true)
if [ -f "$dir/compose.yaml" ]; then
  grep -Eq '^[[:space:]]*ports:' "$dir/compose.yaml" && { echo 'FAIL: compose publishes ports'; fail=1; }
  grep -Eq '^[[:space:]]*internal: true' "$dir/compose.yaml" || { echo 'FAIL: compose network is not internal'; fail=1; }
  grep -Eq '^[[:space:]]*(privileged|network_mode: host)' "$dir/compose.yaml" && { echo 'FAIL: compose escapes the sandbox'; fail=1; }
fi
if [ -f "$dir/kind.yaml" ]; then
  ctx=$(sed -n 's/^name: //p' "$dir/kind.yaml" | head -1)
  case "kind-$ctx" in *prod*) echo 'FAIL: kind context contains prod'; fail=1 ;; esac
fi
[ "$fail" -eq 0 ] && echo "PASS: $set_name target is pinned and isolated"
exit "$fail"