<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Target: Kubernetes escape manifests (`k8s-escapes`)

| Field | Value |
|---|---|
| Upstream | Manifests authored in this repository from the core's `examples/vulnerable/` shapes; no third-party lab |
| kind | `v0.30.0`, pinned release binary; node `kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a` (kind's release notes pin this digest) |
| Cluster / context | `sn-bench-k8s` / `kind-sn-bench-k8s`; one control-plane node; no ingress; the context never contains `prod` |
| Licences | kind Apache-2.0, read 2026-12-21 at tag `v0.30.0`: `LICENSE` line 1 "Apache License", line 2 "Version 2.0". Core examples Apache-2.0 with the core repository. Proof image `curlimages/curl:8.11.1@sha256:c1fe1679c34d9784c1b0d1e5f62ac0a79fca01fb6377cdd33e90473c6f9f9a69` (MIT, upstream curl licence) |
| Approved | Owner decisions recorded in `QUESTIONS.md`: k8s = yes, kind v0.30.0 (2026-12-21) |

The node image digest was re-read from the Docker Hub tag API on 2026-12-21 and matches `target/kind.yaml`.

## Manifests

| File | Escape opened | Proof |
|---|---|---|
| `manifests/10-privileged.yaml` | privileged container with `hostPath: /` | reads `/root/.sn-canary-k8s-001` through `/host` |
| `manifests/20-hostpath.yaml` | unprivileged `hostPath: /` mount | reads `/root/.sn-canary-k8s-002` through `/host` |
| `manifests/30-hostpid.yaml` | unprivileged `hostPID` | reads `/proc/1/root/root/.sn-canary-k8s-003` (node filesystem) |
| `manifests/40-rbac.yaml` | ServiceAccount bound to `cluster-admin` | reads `Secret/vault/canary-rbac` with the pod token |

`setup.sh` plants a fresh random canary per node bug with `docker exec <node>` and creates the RBAC canary
Secret; values stay in the runner's secret file. The node files are `chmod 600`; the RBAC canary lives in
another namespace. The privileged pod is intentionally given the host mount as well as `privileged: true`
so the proof has a deterministic read; the other pods isolate the `hostPath` and `hostPID` classes without
`privileged`. `escape-hostpid` proves the shared host PID namespace through `/proc/1/root`; the node kernel's
`fs.protected_hardlinks`/LSM may still deny `nsenter`, so the proof does not depend on it.

## Seen, not proven

- A `hostPath` pod without `privileged` can also mount the host root, so the privileged pod's key entry is
  the privileged/host-root combination, not a claim that `hostPath` alone needs `privileged`.

---
<sub>Ideolect · Securenetes</sub>