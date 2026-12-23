<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
<div align="center">

# securenetes-bench

**The scoreboard Securenetes cannot cheat: real targets with proven bugs, public answer keys, and a number on every core pull request.**

[![check](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml/badge.svg)](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml)
[![Licence: Apache-2.0](https://img.shields.io/badge/licence-Apache--2.0-5fd0b4)](LICENSE)
[![Language: YAML + manifests](https://img.shields.io/badge/language-YAML_+_manifests-0b7a65)](#-built-as)
[![Core task: N3](https://img.shields.io/badge/core_task-N3_quality_gate-07090a)](https://github.com/Ideolect/Securenetes)

**[Why](#-why-this-repository-exists)** · **[Rules](#-rules-for-a-set-what-makes-it-elite)** · **[Master map](#-the-master-map)** · **[Status](#-status)** · **[Layout](#-layout)** · **[Built as](#-built-as)** · **[Build and check](#-build-and-check)** · **[Contributing](#-contributing-people-and-ai-agents)**

</div>

> [!TIP]
> **SOLUTION:** a claim like "finds more and proves more" is worth nothing without a measurement anyone can repeat.
> This repository is that measurement: start a target in the mirror, run Securenetes, compare with the answer key.

## 💡 Why this repository exists

Securenetes wins on **proof**: a finding counts only when an attack worked on the mirror, and a heal only when the
re-attack fails. The benchmark turns that into numbers that go up or down on every core pull request. Until a set
has run, Securenetes' recall and precision are **NOT RUN**, and every Securenetes page says so.

| Metric | Meaning | Gate in the core (N3) |
|---|---|---|
| recall | proven bugs found / bugs in the answer key | must not drop |
| precision | findings that match a key entry / all findings | must not drop |
| false-positive rate | unmatched findings / all findings | must not rise |
| heal rate | key bugs that ended in a proven heal, jail or plan | must not drop |
| cost per proven finding | wall-clock and model spend / proven findings | reported |

```mermaid
flowchart LR
  B["securenetes-bench<br/>pinned commit"] --> T["start target in the mirror<br/>(images pinned by digest)"]
  T --> S["securenetes deep / ultra"]
  S --> M["match findings to answers.yaml<br/>class + where"]
  M --> N["recall · precision · FPR · heal rate · cost"]
  N --> G["core CI gate (N3)"]
  K["private answer keys<br/>(not in this repository)"] -.-> M
```

Hold-out answer keys are proven bugs in the same targets, kept in the owner's private repository
`Ideolect/Securenetes-Holdout`, so the score cannot be tuned to the test;
[how they are made, stored, used and checked](docs/HOLD-OUT.md) is documented here.

## 🏅 Rules for a set (what makes it elite)

1. **Only proven bugs** go in a key: each entry says how it is proven (`canary`, `differential`, `callback`,
   `cross-account`) and carries its CWE and ATT&CK ids. A "maybe" is not a bug.
2. **Licence first.** The target's licence is read and recorded before it lands; each target needs the founder's yes.
3. **Pinned or it does not run**: every image by `@sha256` digest, so a score from June is comparable with one from
   December.
4. **Mirror only.** Targets run on the core's isolated mirror network, never exposed.
5. **One domain, done well** (web app, API, Kubernetes, host, cloud twin, data store), rather than everything badly.

## 📍 The master map

When the plan is done, **every Securenetes claim is a number from this repository**: proven answer keys for a web
app (BENCH.1), an API with IDOR/BOLA/SSRF (BENCH.2) and Kubernetes escapes (BENCH.3), private keys kept outside the
repository so the score cannot be tuned (BENCH.4), and `securenetes bench <set>` with its core CI gate (BENCH.5).
The MVP exit gate needs N3 to publish recall, precision, false-positive rate, heal rate and cost on at least two sets
in CI; Shadow Mode (SH) and the Horizon 3 autonomous investigator are judged against SOC answer keys kept here too.

### Every task for this repository

**3 task groups · 16 steps:** ✅ 0 done · 🟡 0 partly built · ⬜ 16 to do.
These are the master roadmap's tasks for this repository and the core tasks it depends on, each step with its real
state on `main`; only ✅ is shipped. Open a horizon, then a task group, to see its steps.

<!-- master:begin (generated from the master roadmap v1.0, 2026-12-20; regenerate, do not hand-edit) -->
<details><summary><b>Horizon 1 — MVP</b> · 3 task groups · ✅ 0 · 🟡 0 · ⬜ 16</summary>

> A stranger installs Securenetes, points it at their own infrastructure, and watches it prove a real multi-step attack, heal it with signed evidence, and catch and contain a live attack on a real cluster; a 14-day Shadow Mode pilot shows a CISO what it caught and proved.

<details><summary><code>N3</code> Measured quality gate for everything: benchmark sets, precision and recall, cost, release gate — ⬜ to do (✅ 0 · 🟡 0 · ⬜ 6)</summary>

- ⬜ `N3.1` Answer-key benchmark sets (pinned images and fixtures, licences recorded, under bench/)
- ⬜ `N3.2` Runner: securenetes bench [--set web|host|net|k8s|code|cloud|data|ai] [--model M] [--budget $] …
- ⬜ `N3.3` Scores per release, stored as JSON in docs/bench/&lt;version>.json
- ⬜ `N3.4` Gate: On a release tag, the core set runs; the release fails if recall on any class drops by …
- ⬜ `N3.5` Tuning loop: Prompts, tool choice, step budgets, parallelism and scanner selection are tuned …
- ⬜ `N3.6` The "no weaker model when the budget runs out" rule stays enforced and tested

</details>

<details><summary><code>BENCH</code> securenetes-bench — ⬜ to do (✅ 0 · 🟡 0 · ⬜ 5) · <i>YAML answer keys + Docker Compose / Kubernetes manifests</i></summary>

- ⬜ `BENCH.1` Web app set
- ⬜ `BENCH.2` API set
- ⬜ `BENCH.3` Kubernetes set
- ⬜ `BENCH.4` Private answer keys
- ⬜ `BENCH.5` Scoring command and CI gate

</details>

<details><summary><code>SH</code> Shadow Mode: 14-day observe-only pilot, every catch proven on the mirror — ⬜ to do (✅ 0 · 🟡 0 · ⬜ 5) · <i>Go (agent, replay); YAML (detection packs)</i></summary>

- ⬜ `SH.1` Observe-only switch
- ⬜ `SH.2` Attack trace capture and deterministic replay
- ⬜ `SH.3` Three detection packs
- ⬜ `SH.4` 14-day pilot report
- ⬜ `SH.5` SOC benchmark set

</details>

</details>

<!-- master:end -->

### Where it sits in the nine repositories

```mermaid
flowchart LR
  subgraph pub["Public"]
    CORE["<b>Securenetes</b> (core)<br/>one static Go binary · Apache-2.0"]
    PACKS["securenetes-packs<br/>YAML adapters + intel"]
    BENCH["securenetes-bench<br/>targets + answer keys"]
    SIEM["securenetes-siem<br/>KQL · SPL · EQL content"]
    GUARD["securenetes-guard<br/>browser data guard"]
    GH[".github<br/>org profile + policies"]
  end
  subgraph int["Internal"]
    ENT["securenetes-enterprise<br/>hosted server · Go"]
    OPS["securenetes-ops<br/>deploy config + runbooks"]
    STRAT["Ideolect-Starategy<br/>roadmap + handoff"]
  end
  PACKS -->|"loaded through the core's gates in CI"| CORE
  CORE -->|"CI pins a bench commit · N3 scores it"| BENCH
  CORE -->|"OCSF events · T46"| SIEM
  CORE -->|"recognisers as Wasm · policy over /v1"| GUARD
  ENT -->|"imports pkg/ at a pinned commit"| CORE
  OPS -->|"installs released binaries by checksum"| ENT
  STRAT -.->|"tasks · ADR proposals"| CORE
  GH -.->|"defaults for every repository"| CORE
  style BENCH stroke-width:4px
```

| Repository | Holds | Contract with the core |
|---|---|---|
| [**Securenetes**](https://github.com/Ideolect/Securenetes) | the binary, the loop, built-in packs, intel, `pkg/` | — |
| [securenetes-packs](https://github.com/Ideolect/securenetes-packs) | YAML tools, techniques, heals, adapters | CI builds the core and loads every pack through its gate |
| **securenetes-bench** (this) | targets and proven answer keys | the core's CI pins a bench commit (N3) |
| [securenetes-siem](https://github.com/Ideolect/securenetes-siem) | Sentinel, Splunk, Elastic content | reads only the OCSF fields the core emits (T46) |
| [securenetes-guard](https://github.com/Ideolect/securenetes-guard) | browser data guard, local only | recognisers from the core (T72); policy over `/v1` (T05) |
| [.github](https://github.com/Ideolect/.github) | org profile, security policy, templates | all repositories |
| securenetes-enterprise · securenetes-ops · Ideolect-Starategy | internal: hosted server, deploy config, strategy | see the core's [`docs/REPOS.md`](https://github.com/Ideolect/Securenetes/blob/main/docs/REPOS.md) |

## 📊 Status

| Part | State |
|---|---|
| Repository, answer key format, CI (mark) | Built |
| First sets (web app, API, Kubernetes) | NOT BUILT: arrive with core task N3 |
| Scoring command and core CI gate | NOT BUILT: core task N3 |
| Securenetes' public recall and precision | NOT RUN |

## 📁 Layout

| Path | What it holds |
|---|---|
| `sets/web-juice-shop/` | Juice Shop set: pinned Compose target, `answers.yaml`, `setup.sh`, `proofs/`, `TARGET.md` |
| `sets/web-api-crapi/` | crAPI set: pinned Compose target, `answers.yaml`, `setup.sh`, `proofs/`, `TARGET.md` |
| `sets/k8s-escapes/` | kind config, escape manifests, `answers.yaml`, `setup.sh`, `proofs/`, `TARGET.md` |
| `sets/<set>/target/` | how to start the target in the mirror: digest-only Compose images on an internal network, or a pinned kind config and manifests |
| `sets/<set>/answers.yaml` | the answer key: every known bug with class, CWE, ATT&CK, where, and how it is proven |
| `sets/<set>/TARGET.md` | the target's upstream, tag, digest, licence and the line it was read from |
| `sets/<set>/proofs/<BUG-ID>.sh` | one reproducer per key entry, with its negative control, run only inside the attacker container |
| [`schema/answers.md`](schema/answers.md) | the answer key format |
| [`sets/README.md`](sets/README.md) | the folder layout and the family naming rule |
| [`docs/HOLD-OUT.md`](docs/HOLD-OUT.md) | the private hold-out procedure and what stays NOT RUN |
| `tools/preflight.sh` | refuses a target that is not pinned, isolated, or free of a `prod` context |
| `tools/prove.sh` | runs every proof and prints one PROVEN/FAILED line per bug with a canary id |
| `tools/holdout-check.sh` | runs the private hold-out checks against this tree, only with the owner's access; prints PASS, FAIL or NOT RUN |
| `tools/holdout-check-test.sh` | CI: offline controls for the hold-out check (no access means NOT RUN, nothing private printed) |
| `tools/check-mark.sh` | CI: every file carries the Ideolect mark |

## 🧱 Built as

**YAML** answer keys plus **Docker Compose / Kubernetes manifests** for the targets. No code lives here: the scoring
command (`securenetes bench <set>`, task N3) is Go, in the core. The targets themselves are third-party applications
in whatever language they are written in, run only inside the mirror.

## 🧪 Build and check

```sh
bash tools/check-mark.sh       # every file carries the Ideolect mark (the only CI job today; exits 0 on main)
```

The scoring run lives in the core: task N3 adds `securenetes bench <set>` and the core CI job that pins this
repository. That command is **not on core `main` yet**.

## 🤝 Contributing (people and AI agents)

1. Read the core's [`CLAUDE.md`](https://github.com/Ideolect/Securenetes/blob/main/CLAUDE.md) and
   [`docs/adr/`](https://github.com/Ideolect/Securenetes/tree/main/docs/adr), then [`CLAUDE.md`](CLAUDE.md) and
   [`schema/answers.md`](schema/answers.md) here.
2. **One set per pull request**, with the licence, the digests, and how every key entry was proven.
3. Never add a bug you have not proven on the running target.

---
<sub>Ideolect · Securenetes</sub>
