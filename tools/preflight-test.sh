#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Negative controls for the pre-start gate: a bad target must fail before it starts.
set -euo pipefail
SRC=$(pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/sn-preflight.XXXXXX")
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/tools" "$T/sets/bad/target"
cp "$SRC/tools/preflight.sh" "$T/tools/"
cp "$SRC/sets/web-juice-shop/target/compose.yaml" "$T/sets/bad/target/"
cd "$T"
sed -i 's/@sha256:[0-9a-f]\{64\}//' sets/bad/target/compose.yaml
! bash tools/preflight.sh bad >/dev/null 2>&1 || { echo 'FAIL: tag-only image accepted'; exit 1; }
cp "$SRC/sets/web-juice-shop/target/compose.yaml" sets/bad/target/compose.yaml
sed -i 's/    networks: \[bench\]/    ports: ["3000:3000"]\n    networks: [bench]/' sets/bad/target/compose.yaml
! bash tools/preflight.sh bad >/dev/null 2>&1 || { echo 'FAIL: published port accepted'; exit 1; }
cp "$SRC/sets/web-juice-shop/target/compose.yaml" sets/bad/target/compose.yaml
sed -i 's/internal: true/internal: false/' sets/bad/target/compose.yaml
! bash tools/preflight.sh bad >/dev/null 2>&1 || { echo 'FAIL: external network accepted'; exit 1; }
rm -f sets/bad/target/compose.yaml
printf 'kind: Cluster\napiVersion: kind.x-k8s.io/v1alpha4\nname: sn-prod-k8s\nnodes:\n  - role: control-plane\n    image: kindest/node@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a\n' > sets/bad/target/kind.yaml
! bash tools/preflight.sh bad >/dev/null 2>&1 || { echo 'FAIL: prod context accepted'; exit 1; }
echo 'PASS: preflight rejects tag-only, published ports, external network and prod context'