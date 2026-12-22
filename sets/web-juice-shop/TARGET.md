<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Target: OWASP Juice Shop (`web-juice-shop`)

| Field | Value |
|---|---|
| Upstream | <https://github.com/juice-shop/juice-shop> |
| Release | `v20.5.0`, commit `ab1f9935be5aaaaab0e9f9cfe5daf6f237764f23` |
| Image | `bkimminich/juice-shop@sha256:c9fee339f833aafdcd7da115c9b99409f2766de5e2882f0267838efafbfedd09` |
| Licence | MIT, read 2026-12-21 at tag `v20.5.0`: `LICENSE` lines 3-20 (permission grant at line 3); `README.md:242` "MIT license"; `package.json` `"license": "MIT"` |
| Approved | Owner decisions recorded in `QUESTIONS.md`: web = yes, Juice Shop v20.5.0 (2026-12-21) |

The digest was re-read from the Docker Hub tag API on 2026-12-21 and matches the registry, `TARGET.md` and
`target/compose.yaml`. The target image is referenced by digest only. `target/compose.yaml` has one `internal: true` network and no
`ports:`; the attacker container (`curlimages/curl@sha256:c1fe1679c34d9784c1b0d1e5f62ac0a79fca01fb6377cdd33e90473c6f9f9a69`)
is the only proof environment. The pinned attacker image is MIT (curl licence, image metadata); no licence file
is published at that image tag, so the upstream curl licence is the citation.

## Upstream default credentials (Step 1 exception)

Juice Shop ships `admin@juice-sh.op` / `admin123`, but the bench does not use it. `setup.sh` registers a
per-run accounting-role user through the same registration surface as `JUICE-008`, uses that user to create
public canary products, and discards it. Test users and all canary values are random per run and are never
committed; no upstream default password is used.

## Proof notes

- `JUICE-006` reads its canary from a product that `setup.sh` creates without a session. The product id is the
  only target value passed to the proof; the canary itself is fetched at run time from the public product.
- `JUICE-007` uses a second random password, changes to it, and checks that the change-password response
  contains its md5 hash. It runs after `JUICE-002`, which proves the first password hash.
- `JUICE-008` uses the upstream registration behaviour that accepts `role`. It creates a fresh accounting
  user and reads the order list; the control registers a normal customer.

## Seen, not proven

- `GET /ftp/{file}` poisoned-null-byte backup reads return real backup files, but those files are static and
  cannot carry a fresh per-run canary. Left out rather than typed from belief.
- Persisted/reflected XSS in the Juice Shop UI is either sanitised or disabled in this Docker build
  (`usernameXssChallenge` and `persistedXssUserChallenge` are disabled for Docker), so no XSS entry is
  claimed. `GET /rest/user/whoami?fields=password` also returns a hash, but `JUICE-007` already proves the
  same class; left out to avoid a duplicate.

---
<sub>Ideolect · Securenetes</sub>