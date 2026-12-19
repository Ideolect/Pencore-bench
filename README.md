<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# securenetes-bench

The public benchmark that measures Securenetes (task N3): target systems with known, documented bugs, and the
answer keys that say what a perfect run finds. The core's CI pulls a pinned commit of this repository and reports
recall, precision, false-positive rate and cost per proven finding.

A second, private set of answer keys is kept outside this repository, so that scores cannot be tuned to the test.

## Layout

| Path | What it holds |
|---|---|
| `sets/<set>/target/` | how to start the target in the mirror (compose file or manifests, images pinned by digest) |
| `sets/<set>/answers.yaml` | the answer key: every known bug, with class, CWE, ATT&CK, where, and how it is proven |
| `sets/<set>/LICENSE.md` | the target's licence and where it comes from |
| `schema/answers.md` | the answer key format |

## Status

Empty: the first sets arrive with task N3. Each benchmark application needs the founder's yes after its licence
is read.

---
<sub>Ideolect · Securenetes</sub>
