<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Hold-out answer keys

Hold-out keys measure whether a score was tuned to the public test. They are proven bugs in the **same** targets,
kept out of every public file, and written only by the owner (or a person the owner names in writing).

## Place and access

- Private repository: `Ideolect/securenetes-holdout`, named by the owner on 2026-12-21, created and owned by
  the owner. The public `securenetes-bench` repository, its issues, PRs and CI logs never contain a hold-out
  entry, a hint of one, or its count.
- Only the owner writes entries. Contributors and agents do not see or copy them. Access is granted by the
  owner, not requested in a public issue.
- The repository did not exist on 2026-12-21. Until the owner creates it and grants access: **NOT RUN**. No
  public CI job tries to fetch it and no public workflow has a credential for it.

## Format

The format is exactly `schema/answers.md`: `set`, `target`, `bugs[]` with `id`, `class`, `cwe`, `attack`,
`where`, `proof`. No extra fields. `set` names the same target as the public set, so the core runner can load
`DIR/<set>/answers.yaml` or `DIR/<set>.yaml` through `--key-dir`.

## How an entry is made

1. Start the same pinned target on an isolated network, with a fresh run of the public `setup.sh`.
2. Reproduce a bug that is not in the public key, using a proof file kept in the private repository. The proof
   runs inside the attacker container with only the credentials the bug precondition allows, and its control
   must fail where the bug is absent.
3. Use a fresh random canary per run; keep values out of logs and print only the canary id (first 8 hex of its
   SHA-256), the same rule as the public runner.
4. Accept an entry only after its proof passes three times with fresh canaries in the private environment.
   Then write it in the key and record the target digest, date and proof kind. A bug that cannot be proven is
   left out.

## How the core uses it

`securenetes bench --bench-dir <bench checkout> --key-dir <private key directory>` loads the private key and
never logs key contents. The public runner in this repository does not read that directory and has no flag
for it. A private run produces the same public metrics; its logs still contain only bug ids and canary ids.

## Rotation and incidents

- Rotate hold-out entries when a target or class changes, or when an entry may have leaked. Removal is a
  private commit by the owner; the public repository does not record which entry changed.
- If a hold-out value reaches a public log or file, treat it as a leak: rotate the entry, revoke any token in
  the log, and tell the owner privately.

---
<sub>Ideolect · Securenetes</sub>