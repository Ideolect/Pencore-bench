<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
<div align="center">

# securenetes-bench

**The scoreboard Securenetes cannot cheat: real targets with proven bugs, public answer keys, and a number on every run.**

[![check](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml/badge.svg)](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml)
[![Licence: Apache-2.0](https://img.shields.io/badge/licence-Apache--2.0-5fd0b4)](LICENSE)
[![Core task](https://img.shields.io/badge/core_task-N3_quality_gate-0b7a65)](https://github.com/Ideolect/Securenetes)

</div>

> **SOLUTION:** a claim like "finds more and proves more" is worth nothing without a measurement anyone can repeat.
> This repository is that measurement: start a target in the mirror, run Securenetes, compare with the answer key.

## Why this repository exists

Securenetes wins on **proof**: a finding counts only when an attack worked on the mirror, and a heal only when the
re-attack fails. The benchmark turns that into numbers that go up or down on every core pull request:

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
  K["private answer keys<br/>(not in this repo)"] -.-> M
```

A second, private set of answer keys is kept outside this repository, so the score cannot be tuned to the test.

## Layout

| Path | What it holds |
|---|---|
| `sets/<set>/target/` | how to start the target in the mirror (compose file or manifests, images pinned by digest) |
| `sets/<set>/answers.yaml` | the answer key: every known bug with class, CWE, ATT&CK, where, and how it is proven |
| `sets/<set>/LICENSE.md` | the target's licence and where it comes from |
| `schema/answers.md` | the answer key format |

## Rules for a set (what makes it elite)

1. **Only proven bugs** go in a key: each entry says how it is proven (`canary`, `differential`, `callback`,
   `cross-account`) and carries its CWE and ATT&CK ids. A "maybe" is not a bug.
2. **Licence first.** The target's licence is read and recorded before it lands; each target needs the founder's yes.
3. **Pinned or it does not run**: every image by `@sha256` digest, so a score from June is comparable with one from
   December.
4. **Mirror only.** Targets run on the core's isolated mirror network, never exposed.
5. A set covers one domain well (web app, API, Kubernetes, host, cloud twin, data store) rather than everything badly.

## Build and check

```sh
bash tools/check-mark.sh       # every file carries the Ideolect mark (CI)
# the scoring run lives in the core: task N3 adds `securenetes bench <set>` and the CI job that pins this repository
```

## For AI agents and contributors

- Read the core's `CLAUDE.md` and `docs/adr/` first, then `schema/answers.md`.
- One set per pull request, with the licence, the digests and how every key entry was proven.
- Never add a bug you have not proven on the running target.

## Status

| Part | State |
|---|---|
| Repository, answer key format, CI (mark) | Built |
| First sets | NOT BUILT: arrive with core task N3 |
| Scoring command and core CI gate | NOT BUILT: core task N3 |

---
<sub>Ideolect · Securenetes</sub>
