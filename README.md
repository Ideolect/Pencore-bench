<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
<div align="center">

# securenetes-bench

**The scoreboard Securenetes cannot cheat: real targets with proven bugs, public answer keys, and a number that anyone can repeat.**

[![check](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml/badge.svg)](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml)
[![Licence: Apache-2.0](https://img.shields.io/badge/licence-Apache--2.0-5fd0b4)](LICENSE)
[![Language: YAML + manifests](https://img.shields.io/badge/language-YAML_+_manifests-0b7a65)](#built-as)

</div>

> [!TIP]
> **SOLUTION:** a claim like "finds more and proves more" is worth nothing without a measurement anyone can repeat.
> This repository is that measurement: start a target in the mirror, run Securenetes, compare with the answer key.

Securenetes is one product built to face every attack, and this repository is what keeps that honest. Every
capability, from attack agents to heals, is scored here against bugs that are proven to exist, so the product can only
get stronger and never just louder.

## Why it exists

Securenetes counts a finding only when an attack worked on the mirror, and a heal only when the re-attack fails.
The benchmark turns that into numbers that are measured the same way every time, so quality can only go forward.
A score that has not been measured is reported as **NOT RUN**, never estimated.

| Metric | Meaning |
|---|---|
| recall | proven bugs found / bugs in the answer key |
| precision | findings that match a key entry / all findings |
| false-positive rate | unmatched findings / all findings |
| heal rate | key bugs that ended in a proven heal, jail or plan |
| cost per proven finding | wall-clock time and model spend / proven findings |

## How it works

```mermaid
flowchart LR
  B["securenetes-bench<br/>pinned commit"] --> T["start the target in the mirror<br/>images pinned by digest"]
  T --> S["securenetes deep / ultra"]
  S --> M["match findings to answers.yaml<br/>class + location"]
  M --> N["recall · precision · FP rate · heal rate · cost"]
  K["private hold-out keys<br/>not in this repository"] -.-> M
```

Hold-out answer keys are proven bugs in the same targets, kept in the owner's private repository, so the score
cannot be tuned to the test. How they are made, used and checked is in [docs/HOLD-OUT.md](docs/HOLD-OUT.md).

## Rules for a set

1. **Only proven bugs.** Each key entry says how it is proven (`canary`, `differential`, `callback`,
   `cross-account`) and carries its CWE and ATT&CK ids.
2. **Licence first.** The target's licence is read and recorded before it lands.
3. **Pinned or it does not run.** Every image is pinned by `@sha256` digest, so scores months apart compare.
4. **Mirror only.** Targets run on the core's isolated mirror network, never exposed.
5. **One domain, done well:** web app, API, Kubernetes, host, cloud twin or data store.

## Quick start

```sh
bash tools/preflight.sh web-juice-shop   # refuses a target that is not pinned, isolated, or free of a prod context
bash tools/prove.sh web-juice-shop       # proves every key entry: one PROVEN or FAILED line per bug, with a canary id
bash tools/key-check.sh                  # checks every answer key with the core's own loader
bash tools/check-mark.sh                 # every file carries the Ideolect mark
bash tools/holdout-check.sh              # owner only: PASS, FAIL or NOT RUN, and nothing private is printed
```

Use `web-api-crapi` or `k8s-escapes` for the other sets. Each set's `TARGET.md` and `setup.sh` give the exact steps
for that target.

## Project layout

| Path | What it holds |
|---|---|
| `sets/web-juice-shop/` | OWASP Juice Shop web app set |
| `sets/web-api-crapi/` | crAPI API set (IDOR, BOLA, SSRF and more) |
| `sets/k8s-escapes/` | Kubernetes escape set on a pinned kind cluster |
| `sets/<set>/target/` | how to start the target in the mirror: digest-only Compose images on an internal network, or kind config and manifests |
| `sets/<set>/answers.yaml` | the answer key: every bug with class, CWE, ATT&CK, location and how it is proven |
| `sets/<set>/TARGET.md` | the target's upstream, tag, digest and licence |
| `sets/<set>/proofs/<BUG-ID>.sh` | one reproducer per key entry, with its negative control, run only inside the attacker container |
| [`schema/answers.md`](schema/answers.md) | the answer key format |
| [`sets/README.md`](sets/README.md) | folder layout and naming |
| `tools/` | `preflight.sh`, `prove.sh`, `key-check.sh`, `holdout-check.sh` and their tests, `check-mark.sh` |

## Built as

YAML answer keys plus Docker Compose and Kubernetes manifests for the targets. No product code lives here: scoring
is done by the Go binary in the core. The targets are third-party applications in their own languages, run only in
the mirror.

## Contributing

1. Read the core's [`CLAUDE.md`](https://github.com/Ideolect/Securenetes/blob/main/CLAUDE.md), then
   [`CLAUDE.md`](CLAUDE.md) and [`schema/answers.md`](schema/answers.md) here.
2. One set per pull request, with the licence, the digests, and how every key entry was proven.
3. Never add a bug you have not proven on the running target.

## Licence and contact

Apache License 2.0, see [LICENSE](LICENSE). Each target keeps its own licence, recorded in its `TARGET.md`. Part of
[Securenetes](https://github.com/Ideolect/Securenetes) by [Ideolect](https://github.com/Ideolect) ·
[mhdali@storive.in](mailto:mhdali@storive.in)

---
<sub>Ideolect · Securenetes</sub>
