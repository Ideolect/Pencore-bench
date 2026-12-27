#!/bin/sh
# Ideolect · Pencore | pencore-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Rebuild the page from the committed runs. Same runs and inputs give the same bytes.
set -eu
cd "$(dirname "$0")"
pencore bench page --from runs/2026-12-24.json.md --command '2026-12-24.json=SN_DOCKER_MIRROR=1 pencore bench --set all --bench-dir ../Pencore-bench --bench-commit 5507cecbc63ea8d1c769f27935ea7c6eb7b05704' --from runs/k8s-escapes-2026-12-24.json.md --command 'k8s-escapes-2026-12-24.json=SN_DOCKER_MIRROR=1 pencore bench --set k8s --bench-dir ../Pencore-bench --bench-commit 5507cecbc63ea8d1c769f27935ea7c6eb7b05704' --projects projects.json --records records.json --out .
