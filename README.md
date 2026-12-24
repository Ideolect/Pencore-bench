<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
<div align="center">

# Pencore Bench

**Anyone can say "most capable". This is where Pencore has to prove it.**

[![check](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml/badge.svg)](https://github.com/Ideolect/securenetes-bench/actions/workflows/check.yml)
[![Licence: Apache-2.0](https://img.shields.io/badge/licence-Apache--2.0-5fd0b4)](LICENSE)
[![Built in: YAML](https://img.shields.io/badge/built_in-YAML-0b7a65)](#built-as)
[![Platform: Pencore](https://img.shields.io/badge/platform-Pencore-07090a)](https://github.com/Ideolect/Securenetes)

</div>

> [!TIP]
> **SOLUTION:** start a real vulnerable target in the sandbox, let Pencore attack it, and compare with an answer key of
> bugs that are proven to exist. The number that comes out is one anyone can repeat.

[Pencore](https://github.com/Ideolect/Securenetes) is one cyber security platform against every attack. A claim like that is worth nothing without a
scoreboard it cannot cheat.

> [!NOTE]
> Pencore is the new name of Securenetes. Repositories, commands and environment variables are still called
> `securenetes`, so everything below works exactly as written.

## What is measured

| Number | The question it answers |
|---|---|
| recall | how many of the real bugs did it find? |
| precision | how much of what it said was true? |
| false-positive rate | how much of the analyst's time did it waste? |
| cost per proven bug | what did it cost in time and model spend? |

A score that has not been measured is `NOT RUN`. It is never estimated.

## How it works

```mermaid
flowchart LR
  T["a real target<br/>pinned by digest, no way out"] --> S["Pencore attacks it"]
  S --> M["match against the answer key<br/>class + location"]
  K["public keys"] --> M
  H["private hold-out keys<br/>so nobody can tune to the test"] -.-> M
  M --> N["recall · precision · cost"]
```

| Set | Target |
|---|---|
| `sets/web-juice-shop/` | OWASP Juice Shop, a modern web app |
| `sets/web-api-crapi/` | crAPI, an API full of access-control bugs |
| `sets/k8s-escapes/` | container and cluster escapes on a pinned kind cluster |

How the hold-out works is in [docs/HOLD-OUT.md](docs/HOLD-OUT.md).

## Rules for a set

1. **Only proven bugs.** Every entry says how it was proven: `canary`, `differential`, `callback` or `cross-account`.
2. **Every proof has a control** that must fail when the bug is not there.
3. **Pinned or it does not run.** Images by `@sha256`, so scores months apart can be compared.
4. **No way out.** Targets run on an isolated network and are never exposed.
5. **Licence first**, read and recorded in `TARGET.md` before the target lands.

## Run it

```sh
bash tools/preflight.sh web-juice-shop   # refuses a target that is not pinned and isolated
bash tools/prove.sh web-juice-shop       # one PROVEN or FAILED line per bug
bash tools/key-check.sh                  # every answer key through the core's own loader
bash tools/check-mark.sh                 # every file carries the Ideolect mark
bash tools/holdout-check.sh              # owner only: PASS, FAIL or NOT RUN, and nothing private is printed
```

The other sets are `web-api-crapi` and `k8s-escapes`; each one's `TARGET.md` and `setup.sh` give its exact steps.

## Layout

| Path | What it holds |
|---|---|
| `sets/<set>/answers.yaml` | the answer key ([format](schema/answers.md)) |
| `sets/<set>/proofs/` | one reproducer per bug, with its control |
| `sets/<set>/target/` · `TARGET.md` · `setup.sh` | the target, its source and licence, and how it starts |
| `tools/` | preflight, proof runner, key check, hold-out check and their tests |

## Built as

YAML keys, shell proofs, and Compose or Kubernetes manifests for the targets. Scoring is done by the Go binary in the
core.

## For build agents

- A harder target is worth more than an easier number.
- Never add a bug you have not proven on the running target, and never change a key to make a score look better.
- One set per pull request, with the licence, the digests and the proof output.
- Read the core's [`CLAUDE.md`](https://github.com/Ideolect/Securenetes/blob/main/CLAUDE.md), then [`CLAUDE.md`](CLAUDE.md) and
  [`schema/answers.md`](schema/answers.md) here.

## Licence and contact

Apache License 2.0: [LICENSE](LICENSE). Each target keeps its own licence, recorded in its `TARGET.md`. Part of [Pencore](https://github.com/Ideolect/Securenetes) by
[Ideolect](https://github.com/Ideolect) · [mhdali@storive.in](mailto:mhdali@storive.in)

---
<sub>Ideolect · Securenetes</sub>
