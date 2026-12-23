<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Hold-out answer keys

Hold-out keys measure whether a score was tuned to the public test. They are proven bugs in the **same** pinned
targets, kept out of every public file, and written in the private repository under the owner's instruction.

## Place and access

- Private repository: `Ideolect/Securenetes-Holdout`, created by the owner. The public `securenetes-bench`
  repository, its issues, PRs and CI logs never contain a hold-out entry, a hint of one, or its count.
- Only people the owner names in writing may write entries. Contributors and other agents do not see or copy
  them.
- Access is granted by the owner, not requested in a public issue. Public CI has no credential for the private
  repository and never fetches it. The private repository runs its own checks.

## Format

The format is exactly `schema/answers.md`: `set`, `target`, `bugs[]` with `id`, `class`, `cwe`, `attack`,
`where`, `proof`. No extra fields. `set` names the same target as the public set, so the core runner can load
`DIR/<set>/answers.yaml` or `DIR/<set>.yaml` through `--key-dir`.

## How an entry is made

1. Start the same pinned target on an isolated network, with a fresh run of the public `setup.sh` and private
   setup for private canaries.
2. Reproduce a bug that is not in the public key, using a proof file kept in the private repository. The proof
   runs inside the attacker container with only the credentials the bug precondition allows, and its control
   must fail where the bug is absent. Where a private entry shares a target object with a public entry, the
   private proof uses a different canary object and the key records the distinct proof.
3. Use a fresh random canary per run; keep values out of logs and print only the canary id (first 8 hex of its
   SHA-256), the same rule as the public runner.
4. Accept an entry only after its proof passes three times with fresh canaries in the private environment.
   Then write it in the key and record the target digest, date and proof kind. A bug that cannot be proven is
   left out.
5. Check every private key with the core's own `internal/bench.LoadAnswers` at a pinned core commit. The
   private `--key-dir` check must show that a private key is selected; a missing private key is `NOT RUN`,
   never a silent fallback to the public key.

## How the core uses it

`securenetes bench --bench-dir <bench checkout> --key-dir <private key directory>` loads the private key and
never logs key contents. The public runner in this repository does not read that directory and has no flag
for it. A private run produces the same public metrics; its logs still contain only bug ids and canary ids.
The private repository keeps its own runner and core-loader checks; public CI does not run them.

## Checking from this repository

`tools/holdout-check.sh` lets the owner run the private repository's own checks against this checkout without
copying anything into it: its keys through the core loader, and its leak check over this tree, so a public
change can be checked before it is pushed.

```sh
SN_HOLDOUT_TOKEN=<read-only token for the private repository> bash tools/holdout-check.sh
SN_HOLDOUT_DIR=<a private checkout> bash tools/holdout-check.sh        # or use a local checkout
```

- Without either variable it prints `hold-out check: NOT RUN` and exits 3, and fetches nothing. Public CI never
  has either, so it never runs there.
- It prints exactly one line, `PASS`, `FAIL` or `NOT RUN`: never an entry, id, place, hint, count or the token.
  Public pull requests report the hold-out only in that form.
- The token reaches git through the environment, never the command line, and is not passed to the private
  checks. The clone lives in a private temporary folder that is removed on exit.
- `tools/holdout-check-test.sh` (in CI, offline) proves these rules with a stand-in private repository.

## Rotation and incidents

- Rotate hold-out entries when a target or class changes, or when an entry may have leaked. Removal is a
  private commit; the public repository does not record which entry changed.
- If a hold-out value reaches a public log or file, treat it as a leak: rotate the entry, revoke any token in
  the log, and tell the owner privately.

---
<sub>Ideolect · Securenetes</sub>