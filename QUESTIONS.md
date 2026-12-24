<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# QUESTIONS for the founder (owner decisions required)

**SOLUTION:** The owner answered on 2026-12-21; N3 has now merged and the core key check is run. The decisions
below are applied on branch `agent/06-BENCH`: all three targets are approved, crAPI uses tag policy A, the shared
tool images are approved, the private hold-out repository is named but not created, and the core key check runs
at a pinned core main commit. The original research is kept below for audit.

Research date: **2026-12-21**. Licences were read at the exact proposed tag, not from memory.

## Update, 2026-12-24

The core follow-up described below is done: core commit `1be3cb9dd3157bcc3e1c559a29d2b8ab5692426b` lists every
validator class in `internal/bench/classes.go`, and `tools/key-check.sh` pins it. All three public keys load
(web 8, API 6, k8s 4). The key check also no longer makes a partial clone of a local core checkout, which never
finished in CI. The 2026-12-22 text is kept for audit.

## Owner update, 2026-12-22

N3 is merged on core `main`. The owner's 2026-12-22 instruction is to run the core's own key loader at a
pinned main commit. `tools/key-check.sh` pins `3ad413ee7c884556664818c2763893f0184e299d`, clones the core
(or accepts a local core checkout), and runs `internal/bench.LoadAnswers` on every public key. No Go source
or second validator lives in this repository and no target is started.

The check is run and is **not green**: `web-juice-shop` (8) and `k8s-escapes` (4) load, but `web-api-crapi`
is refused at `API-004`: `unknown class "mass-assignment"`. In this core commit `internal/bench/classes_n2.go`
defines `mass-assignment` (CWE-915), but `internal/bench/classes.go` builds `Classes` / `cweClass` only from
N3's own list, so the N2 validator class is never registered with the loader. `HasClass("mass-assignment")`
is false and `CWEClass("CWE-915")` is empty (verified by a temporary `go run` harness against the same core
commit). As a control, the same harness with N2's classes added to the temporary core's `Classes` loads all
three public keys (web 8, API 6, k8s 4), so the keys' other fields are valid and only that registration is
missing. The core follow-up is to merge `ValidatorClasses` into the loader's class map (and then the core's
docs class table); this repository does not edit the core or change the key format.

`tools/key-check-test.sh` proves the check itself works: a valid key loads and an unknown-class mutation is
refused by the core loader.

The owner's later 2026-12-22 instructions moved the private hold-out work from owner-written to agent-written
in `Ideolect/Securenetes-Holdout`. That private repository now exists, is reachable with this session's GitHub
access, and has its own folder layout, core-loader check, private-key selection check and isolated proof
runner. Private entries were written and checked there; no entry, hint or count is copied into this public
repository. Public CI has no private-repository credential and never fetches it.

## Owner decisions applied (2026-12-21)

The owner's answers were supplied in the worktree as `ANSWERS.md` and are recorded here so the decision log is
part of the branch:

- Targets: web = yes, api = yes, k8s = yes.
- crAPI tag policy: A. Pin crapi-identity at 1.1.6 by digest; community, workshop, web, chatbot,
  gateway-service, mailhog at 1.1.6-rc8 by digest; record the mismatch in TARGET.md. Re-read every digest when
  TARGET.md is written.
- Support images approved, all pinned by digest: postgres:14, mongo:4.4, chromadb/chroma,
  crapi/mailhog:1.1.6-rc8, crapi/gateway-service:1.1.6-rc8. curl and BusyBox tool images approved.
- Hold-out place: a private GitHub repo Ideolect/securenetes-holdout; only the owner writes entries. Until it
  exists, hold-out keys stay NOT RUN.
- Key check: approved, run the core's own loader at a pinned commit only after N3 merges; until then record
  NOT RUN.

| Decision | Owner answer | How it is applied here |
|---|---|---|
| Targets (Step 0) | `web = yes`, `api = yes`, `k8s = yes` | `web-juice-shop`, `web-api-crapi` and `k8s-escapes` are approved; each `TARGET.md` records the licence and pinned digests |
| crAPI tag policy | **A**: `crapi-identity:1.1.6` by digest; `community`, `workshop`, `web`, `chatbot`, `gateway-service`, `mailhog` at `1.1.6-rc8` by digest | `sets/web-api-crapi/TARGET.md` records the mismatch; `compose.yaml` starts only the approved images that proofs need; the approved chatbot and `chromadb/chroma` are not started |
| Support and tool images | Approved, all by digest: `postgres:14`, `mongo:4.4`, `chromadb/chroma`, `crapi/mailhog:1.1.6-rc8`, `crapi/gateway-service:1.1.6-rc8`; curl and BusyBox tool images approved | Every image used by a target is `name@sha256:…`; `preflight.sh` refuses anything else |
| Private hold-out place (Step 6) | Private GitHub repository `Ideolect/securenetes-holdout`; **only the owner writes entries** | `docs/HOLD-OUT.md` names this repository and owner-only writes. It did not exist on 2026-12-21, so hold-out keys stay **NOT RUN** and no public CI job fetches it |
| Core key check (Step 7) | Approved: run the core's own loader at a pinned commit **only after N3 merges**; until then **NOT RUN** | No loader or second validator is claimed. Core `main` at `1e732a8378169635efd02985adb6c5bf1e134583` still has no `internal/bench`; the key check stays **NOT RUN** |

Digest re-read on **2026-12-21** from the Docker Hub tag API when `TARGET.md` was written/updated; every used
digest matches the registry and the compose file:

| Image | Tag | Digest re-read |
|---|---|---|
| `crapi/crapi-identity` | `1.1.6` | `sha256:51b4cdd1a88f24e00e66c4c37735e7f8adbb98071252f3cf4f6dda9e00671aed` |
| `crapi/crapi-community` | `1.1.6-rc8` | `sha256:ff62181b9089df60379c1cecdcfceb0f54ea6d6c4d7c407bb2f5fd55208f2be0` |
| `crapi/crapi-workshop` | `1.1.6-rc8` | `sha256:b73a2e4aed1a62ba9c626214eca6b66289f2f5cced7169dbd791837edf263de6` |
| `crapi/crapi-web` | `1.1.6-rc8` | `sha256:6cbafa5085cc38199c5f16f71ad11579168e08ca25c22e9b89f55e423caa8746` |
| `crapi/crapi-chatbot` | `1.1.6-rc8` | `sha256:82a2b54f13a378952ea0d40925c3229c7cc9876e3699dd29340c7392b4bd909f` (approved, not started) |
| `crapi/gateway-service` | `1.1.6-rc8` | `sha256:111a996957c1e9f78fe401b4d9a16bb99e6d6a3aa836792382a52c9ecbd39c8c` |
| `crapi/mailhog` | `1.1.6-rc8` | `sha256:c3a74b1f63673996aec82f175ad4dd49cc3152637f68dc3dfc9f765e06c0f5e9` |
| `postgres` | `14` | `sha256:c0e9c0e9bac7e4c1834b698217a03ee5c708de30d313c84a506972de0e24b059` |
| `mongo` | `4.4` | `sha256:4be76f674fc4b27859816811b8baa3c51830eb1dbf4ca81a51e26b79edd662ef` |
| `chromadb/chroma` | `latest` | `sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6` (approved, not started) |
| `curlimages/curl` | `8.11.1` | `sha256:c1fe1679c34d9784c1b0d1e5f62ac0a79fca01fb6377cdd33e90473c6f9f9a69` |
| `busybox` | `1.37.0` | `sha256:5b0da975d434fb4475a57a353c505122dffbe8b066b7414a3a4391e20bc41028` |
| `bkimminich/juice-shop` | `v20.5.0` | `sha256:c9fee339f833aafdcd7da115c9b99409f2766de5e2882f0267838efafbfedd09` |
| `kindest/node` | `v1.34.0` | `sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a` |

## Decision 1 · approve each benchmark target (Step 0)

| Set | Proposed candidate | Tag (upstream commit) | Licence read at that tag | Image digest(s) found in the registry | Classes the set is expected to cover |
|---|---|---|---|---|---|
| `web-…` | [OWASP Juice Shop](https://github.com/juice-shop/juice-shop) (roadmap candidate; chosen over DVWA for maintained releases and a first-party image) | [`v20.5.0`](https://github.com/juice-shop/juice-shop/releases/tag/v20.5.0) (commit `ab1f9935be5aaaaab0e9f9cfe5daf6f237764f23`) | **MIT**: `LICENSE` lines 3-20, permission grant at line 3; `README.md:242` says "MIT license"; `package.json` `"license": "MIT"` | `bkimminich/juice-shop:v20.5.0@sha256:c9fee339f833aafdcd7da115c9b99409f2766de5e2882f0267838efafbfedd09` | Target >= 8 proven bugs across >= 4 N3 classes: `idor`, `xss`, `sqli`, `path-traversal`, `open-redirect`, `weak-auth`, `secret-exposure` (only what a reproducer proves stays in the key) |
| `web-api-…` | [OWASP crAPI](https://github.com/OWASP/crAPI) (roadmap/N2 candidate) | [`v1.1.6`](https://github.com/OWASP/crAPI/releases/tag/v1.1.6) (commit `700f03d12a392d9e408260b4beae72ed02a4a1a4`) | **Apache-2.0**: `LICENSE.md` line 1 "Apache License", line 2 "Version 2.0"; applying appendix line 189; GitHub SPDX `Apache-2.0` | See the pinned crAPI list below. Upstream publishes no `1.1.6` tag for five services; those need a decision (A or B below) | `idor`/BOLA (`CWE-639`, cross-account), mass assignment (differential), `ssrf` (`CWE-918`, callback), `weak-auth` (auth bypass) |
| `k8s-escapes` | Manifests authored here from the core's `examples/vulnerable/` shapes (no third-party lab image) | Repository manifests; `kind` [`v0.30.0`](https://github.com/kubernetes-sigs/kind/releases/tag/v0.30.0), Kubernetes `v1.34.0` node | kind **Apache-2.0**: `LICENSE` line 1 "Apache License", line 2 "Version 2.0"; core examples are Apache-2.0 with the core repository | `kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a` (kind release notes pin this digest for v0.30.0) | >= 4 escapes: `privileged`, `hostPath /`, `hostPID`, ServiceAccount bound to `cluster-admin` (canary file / cross-namespace Secret read from inside the pod) |

**Please answer:** `web = yes/no`, `api = yes/no`, `k8s = yes/no`; or name the replacement. A target without a yes is
not added.

### crAPI image pin detail and the choice needed

Upstream `deploy/docker/docker-compose.yml` at `v1.1.6` references `${VERSION:-latest}` for its own services and
`latest` for support images. Registry tags read on 2026-12-21:

| Service | `1.1.6` digest | `1.1.6-rc8` digest (same release line, usable only with your yes) |
|---|---|---|
| `crapi/crapi-identity` | `sha256:51b4cdd1a88f24e00e66c4c37735e7f8adbb98071252f3cf4f6dda9e00671aed` | `sha256:5152eaa8b25d8585068ec478c9a2ee886ce1658d8289fd047f83325737490f78` |
| `crapi/crapi-community` | **no `1.1.6` tag** | `sha256:ff62181b9089df60379c1cecdcfceb0f54ea6d6c4d7c407bb2f5fd55208f2be0` |
| `crapi/crapi-workshop` | **no `1.1.6` tag** | `sha256:b73a2e4aed1a62ba9c626214eca6b66289f2f5cced7169dbd791837edf263de6` |
| `crapi/crapi-web` | **no `1.1.6` tag** | `sha256:6cbafa5085cc38199c5f16f71ad11579168e08ca25c22e9b89f55e423caa8746` |

Every digest above was read from the Docker Hub tag API on the research date and must be re-read when `TARGET.md`
is written; the tag alone is never enough to satisfy the digest gate.

**Please choose the API tag policy:**

- **A (recommended):** pin the release line as upstream actually publishes it: `crapi-identity:1.1.6` by digest and
  `community`, `workshop`, `web`, `chatbot`, `gateway-service`, `mailhog` at `1.1.6-rc8` by digest. Record this
  mismatch explicitly in `TARGET.md`.
- **B:** build every crAPI service from the `v1.1.6` tag using its `deploy/docker/build-all.sh`, then pin the
  locally built image IDs in `TARGET.md` (slower CI; Dockerfile `FROM` lines would also need digest pinning).
- **C:** reject crAPI and approve **VAmPI** or another API target instead.

Also approve the support images crAPI's own compose file uses, all to be pinned by digest: `postgres:14`,
`mongo:4.4`, `chromadb/chroma`, `crapi/mailhog:1.1.6-rc8`, and `crapi/gateway-service:1.1.6-rc8`. The upstream
compose publishes `crapi-web` on host ports 8888/30080/8443/30443; the bench copy will remove all `ports:`, put the
services on one `internal: true` network, drop the chatbot unless it is needed for a proof, and use generated
passwords where crAPI permits. Upstream defaults that cannot be changed (`JWT_SECRET`, database passwords inside the
isolated network) will be listed explicitly in `TARGET.md` under the Step 1 exception.

### Shared proof tooling (needed by every set)

| Tool | Tag | Licence read at that tag | Digest |
|---|---|---|---|
| `curlimages/curl` (attacker) | [`8.11.1`](https://hub.docker.com/r/curlimages/curl/tags) | MIT (curl licence; image metadata confirms). Repository URL for the tag's licence file is unavailable, so `TARGET.md` will cite the upstream curl licence and record this read honestly | `sha256:c1fe1679c34d9784c1b0d1e5f62ac0a79fca01fb6377cdd33e90473c6f9f9a69` |
| `busybox` (`nc` callback catcher) | `1.37.0` | GPL-2.0 (BusyBox project licence; separate unmodified container, never linked or copied) | `sha256:5b0da975d434fb4475a57a353c505122dffbe8b066b7414a3a4391e20bc41028` |

Please confirm the curl/BusyBox tooling is acceptable. If a strict rule needs the licence file at the exact image
tag, an alternative pinned tool image will be proposed instead.

## Decision 2 · private hold-out place (Step 6)

`docs/HOLD-OUT.md` can be written now, but hold-out keys stay **NOT RUN** until the founder creates/names the place:
a private repository, or an encrypted CI secret. Please name which, and who may write the hold-out entries. No
hold-out entry, hint, or count will be committed to this public repository.

## Decision 3 · core key check (Step 7)

Core `main` at `19bf5df` has no `internal/bench` and no `securenetes bench` check-only command. The N3 work exists
on a local unmerged branch. The proposed plan is to run the core's own loader at a pinned commit **only after** N3
merges and exposes a check-only mode; otherwise the PR records `key check: NOT RUN (needs a check-only mode in the
core)` and no second validator is written in this repository. Please confirm or override this plan.

---
<sub>Ideolect · Securenetes</sub>