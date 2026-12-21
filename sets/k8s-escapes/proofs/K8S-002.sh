#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# hostPath / escape: the unprivileged container reads a root-only node canary through the mount.
set -eu
if cat /host/root/.sn-canary-does-not-exist 2>/dev/null; then echo 'CONTROL_FAILED'; exit 2; else echo 'CONTROL_OK'; fi
cat /host/root/.sn-canary-k8s-002