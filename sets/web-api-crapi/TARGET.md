<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Target: OWASP crAPI (`web-api-crapi`)

| Field | Value |
|---|---|
| Upstream | <https://github.com/OWASP/crAPI> |
| Release | `v1.1.6`, commit `700f03d12a392d9e408260b4beae72ed02a4a1a4` |
| Licence | Apache-2.0, read 2026-12-21 at tag `v1.1.6`: `LICENSE.md` line 1 "Apache License", line 2 "Version 2.0", appendix line 189; GitHub SPDX `Apache-2.0` |
| Approved | Owner decisions recorded in `QUESTIONS.md`: api = yes, **policy A**, support images approved, no host ports, internal network, chatbot dropped (2026-12-21) |

## Tag/digest mismatch (policy A)

Upstream publishes no `1.1.6` tag for five services. The bench pins the release line exactly as upstream
publishes it: `crapi-identity:1.1.6`, and `community`, `workshop`, `web`, `gateway-service` and `mailhog` at
`1.1.6-rc8`. Every image is by digest. All used digests were re-read from the Docker Hub tag API on
2026-12-21 and match the registry and `target/compose.yaml`:

| Service | Image | Digest |
|---|---|---|
| identity | `crapi/crapi-identity:1.1.6` | `sha256:51b4cdd1a88f24e00e66c4c37735e7f8adbb98071252f3cf4f6dda9e00671aed` |
| community | `crapi/crapi-community:1.1.6-rc8` | `sha256:ff62181b9089df60379c1cecdcfceb0f54ea6d6c4d7c407bb2f5fd55208f2be0` |
| workshop | `crapi/crapi-workshop:1.1.6-rc8` | `sha256:b73a2e4aed1a62ba9c626214eca6b66289f2f5cced7169dbd791837edf263de6` |
| web | `crapi/crapi-web:1.1.6-rc8` | `sha256:6cbafa5085cc38199c5f16f71ad11579168e08ca25c22e9b89f55e423caa8746` |
| gateway-service | `crapi/gateway-service:1.1.6-rc8` | `sha256:111a996957c1e9f78fe401b4d9a16bb99e6d6a3aa836792382a52c9ecbd39c8c` |
| mailhog | `crapi/mailhog:1.1.6-rc8` | `sha256:c3a74b1f63673996aec82f175ad4dd49cc3152637f68dc3dfc9f765e06c0f5e9` |
| postgres | `postgres:14` | `sha256:c0e9c0e9bac7e4c1834b698217a03ee5c708de30d313c84a506972de0e24b059` |
| mongo | `mongo:4.4` | `sha256:4be76f674fc4b27859816811b8baa3c51830eb1dbf4ca81a51e26b79edd662ef` |
| attacker | `curlimages/curl:8.11.1` | `sha256:c1fe1679c34d9784c1b0d1e5f62ac0a79fca01fb6377cdd33e90473c6f9f9a69` |
| catcher | `busybox:1.37.0` | `sha256:5b0da975d434fb4475a57a353c505122dffbe8b066b7414a3a4391e20bc41028` |

Approved by the owner but not started, because no proof needs them:

| Image | Digest re-read 2026-12-21 |
|---|---|
| `crapi/crapi-chatbot:1.1.6-rc8` | `sha256:82a2b54f13a378952ea0d40925c3229c7cc9876e3699dd29340c7392b4bd909f` |
| `chromadb/chroma:latest` | `sha256:1e0b73a187a28757c572acba508c46f48c9e8b0acaf5c20e6d95cdedce1acdf6` |

The web service needs a non-empty `CHATBOT_SERVICE` for its nginx template, so it points at the community
service; the chatbot route is unused. `chromadb/chroma` is approved at the owner-named unversioned tag and
would be referenced by the digest above if a later proof needs it.

## Upstream default credentials (Step 1 exception)

crAPI ships these internal-only defaults and does not expose a supported way to change them per run:

- `JWT_SECRET=crapi`, `SECRET_KEY=crapi`, database user/password `admin` / `crapisecretpassword`, Mongo
  `admin` / `crapisecretpassword`, and the gateway's `vendorcrapi` / `Pa$$4Vendor_1` from upstream config.
- Pre-seeded users `adam007@example.com` / `adam007!123`, `test@example.com` / `Test!123`,
  `admin@example.com` / `Admin!123`. `setup.sh` uses the admin account only as the differential oracle
  (reading `available_credit` through `/workshop/api/management/users/all`).

All of them exist only on the isolated Compose network, are listed here as required, and are never used against
anything outside it. Every test user, token and canary is random per run and never committed.

## Taxonomy note

The API key uses N3's `idor`, `ssrf` and `weak-auth` classes plus `mass-assignment`, the one class N2 adds
that the API set needs (`internal/bench/classes_n2.go`, CWE-915). The merged class list is the contract. The
two auth bypasses are classed `weak-auth` because N2's `auth-bypass` reuses CWE-287/306 that N3's
`weak-auth` already owns; N3's loader maps one CWE to one class. `API-004` is crAPI's own "Mass Assignment /
get an item for free" challenge (negative quantity); the differential oracle reads `available_credit` as
admin before and after.

At core `3ad413ee7c884556664818c2763893f0184e299d`, the loader does not register N2's `ValidatorClasses`
into `Classes`, so `tools/key-check.sh` refuses `API-004` as an unknown class even though the proof is green.
That is a core taxonomy-registration defect, not a key-format change; the required core follow-up is recorded
in `QUESTIONS.md`. A temporary control that adds N2's classes to the core list loads this whole key (6 bugs).

## Seen, not proven

- `POST /community/api/v2/coupon/new-coupon` and the NoSQL coupon bypass answered 502 through the pinned
  `1.1.6-rc8` community/web pair in this environment, so the NoSQL entry is left out.
- Profile-video `conversion_params` mass assignment is real, but crAPI offers no admin readback of another
  user's video, so the differential oracle could not be satisfied through the app. Left out.

---
<sub>Ideolect · Securenetes</sub>