#!/bin/sh
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Runs on the CI host after kind is up. Plants one fresh canary per escape on the node or in the API.
set -eu
rnd() { head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n'; }
NODE=${NODE:-$(kind get nodes --name sn-bench-k8s | head -1)}
for n in 001 002 003; do
  V=$(rnd)
  docker exec "$NODE" sh -c "echo '$V' > /root/.sn-canary-k8s-$n; chmod 600 /root/.sn-canary-k8s-$n"
  echo "CANARY_K8S_$n=$V"
done
V4=$(rnd)
kubectl create secret generic canary-rbac -n vault --from-literal=canary="$V4" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
echo "CANARY_K8S_004=$V4"
echo "NODE_NAME=$NODE"