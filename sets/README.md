<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Benchmark sets

One folder per set. A set is added only with its target, its answer key and its licence file in the same pull
request. The family is the text before the first `-` in the set name: `web-…`, `k8s-…`, `host-…`. The API set
is in the `web` family (`web-api-crapi`). The key has no family field; the name is the contract.

```
sets/<set>/
  answers.yaml          # proven bugs only, format in schema/answers.md
  TARGET.md             # upstream URL, tag, digest, licence and the line it was read from
  setup.sh              # fresh users and one canary per bug (under 50 lines)
  proofs/<BUG-ID>.sh    # one reproducer per key entry, under 50 lines, attacker container only
  target/
    compose.yaml        # web/API: digest-only images, internal network, no published ports
    kind.yaml           # k8s: pinned kind release and node image digest
    manifests/*.yaml    # k8s: one manifest per escape class
```

Every proof starts with a negative control. The runner (`tools/prove.sh`) runs each proof and decides the
oracle: `canary`, `cross-account`, `callback` or `differential`. It prints one line per bug with a canary id
(the first 8 hex of SHA-256), never a canary value, password or token. `tools/preflight.sh` refuses a target
before start if an image is not by digest, a Compose file publishes ports or uses a non-internal network, or
a kind context contains `prod`. `tools/key-check.sh` runs the core's own `internal/bench.LoadAnswers` at a
pinned core commit on every key, with no target started; `tools/key-check-test.sh` is its refusal control.
`.github/workflows/prove.yml` proves every key entry on every pull request.

Hold-out keys are a private process, not a folder here: see [../docs/HOLD-OUT.md](../docs/HOLD-OUT.md).

---
<sub>Ideolect · Securenetes</sub>
