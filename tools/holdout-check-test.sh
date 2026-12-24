#!/usr/bin/env bash
# Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
# Controls for tools/holdout-check.sh, offline, with a stand-in private repository and a stand-in git:
# no access is NOT RUN and fetches nothing; PASS and FAIL follow the private checks; nothing the private checks
# print, and never the token, reaches the output; the token is not on any command line and not passed on.
set -uo pipefail
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/sn-holdout-test.XXXXXX"); trap 'rm -rf "$T"' EXIT INT TERM
fails=0
no() { echo "FAIL: $*"; fails=$((fails + 1)); }
SECRET='private-entry-marker-7f3a'
TOKEN='ghs_test-token-not-real-91c2'

mkpriv() { # dir exit-code
  mkdir -p "$1/tools"
  cat > "$1/tools/check.sh" <<EOF
#!/usr/bin/env bash
echo "$SECRET"; echo "$SECRET" >&2
env > "$T/check.env"; printf '%s\n' "\$@" > "$T/check.args"
exit $2
EOF
}
mkdir -p "$T/bin" "$T/tmp"
cat > "$T/bin/git" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$T/git.argv"
i=0; while [ "\$i" -lt "\${GIT_CONFIG_COUNT:-0}" ]; do k=GIT_CONFIG_KEY_\$i; v=GIT_CONFIG_VALUE_\$i; printf '%s\n' "\${!k}=\${!v}" >> "$T/git.cfg"; i=\$((i + 1)); done
[ -f "$T/git.fail" ] && { echo 'fatal: repository not found'; exit 128; }
dest=\${@: -1}
mkdir -p "\$dest/tools"; cp "$T/priv-ok/tools/check.sh" "\$dest/tools/check.sh"
EOF
chmod +x "$T/bin/git"
mkpriv "$T/priv-ok" 0; mkpriv "$T/priv-bad" 1; mkdir -p "$T/priv-none"
run() { env -u SN_HOLDOUT_TOKEN -u SN_HOLDOUT_DIR PATH="$T/bin:$PATH" TMPDIR="$T/tmp" GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.sn-test \
  GIT_CONFIG_VALUE_0=kept "$@" bash "$ROOT/tools/holdout-check.sh"; }

out=$(run); rc=$?
[ "$rc" = 3 ] || no "no access must exit 3, got $rc"
case "$out" in 'hold-out check: NOT RUN'*) ;; *) no "no access must say NOT RUN: $out" ;; esac
[ ! -f "$T/git.argv" ] || no 'no access must not run git'

out=$(run SN_HOLDOUT_DIR="$T/priv-ok"); rc=$?
[ "$rc" = 0 ] && [ "$out" = 'hold-out check: PASS' ] || no "passing private checks must print only PASS: rc=$rc $out"
grep -qx -- '--bench' "$T/check.args" && grep -qx -- "$ROOT" "$T/check.args" || no 'private checks must get --bench <this tree>'

out=$(run SN_HOLDOUT_DIR="$T/priv-bad"); rc=$?
[ "$rc" = 1 ] && case "$out" in 'hold-out check: FAIL'*) true ;; *) false ;; esac || no "failing private checks must FAIL: rc=$rc $out"
case "$out" in *"$SECRET"*) no 'private output leaked' ;; esac

out=$(run SN_HOLDOUT_DIR="$T/priv-none"); rc=$?
[ "$rc" = 1 ] || no "a private repository without tools/check.sh must FAIL, got $rc"

rm -f "$T/check.env"
out=$(run SN_HOLDOUT_TOKEN="$TOKEN"); rc=$?
[ "$rc" = 0 ] && [ "$out" = 'hold-out check: PASS' ] || no "token clone must PASS: rc=$rc $out"
grep -q 'clone -q --depth 1 https://github.com/Ideolect/Securenetes-Holdout.git' "$T/git.argv" || no 'clone URL'
grep -qF "$TOKEN" "$T/git.argv" && no 'token on the git command line'
want=$(printf 'x-access-token:%s' "$TOKEN" | base64 | tr -d '\n')
grep -qxF "http.https://github.com/.extraheader=AUTHORIZATION: basic $want" "$T/git.cfg" || no 'token not given to git through the environment'
grep -qx 'core.sn-test=kept' "$T/git.cfg" || no 'git config already in the environment was dropped'
[ -f "$T/check.env" ] || no 'private checks did not run after the clone'
grep -qF "$TOKEN" "$T/check.env" && no 'token passed on to the private checks'
grep -q "$want" "$T/check.env" && no 'auth header passed on to the private checks'
case "$out" in *"$TOKEN"*|*"$SECRET"*) no 'token or private output in the result' ;; esac

touch "$T/git.fail"
out=$(run SN_HOLDOUT_TOKEN="$TOKEN"); rc=$?
[ "$rc" = 1 ] && case "$out" in 'hold-out check: FAIL'*) true ;; *) false ;; esac || no "failed clone must FAIL: rc=$rc $out"
case "$out" in *"$TOKEN"*|*'not found'*) no 'clone error or token in the result' ;; esac
rm -f "$T/git.fail"

out=$(run SN_HOLDOUT_TOKEN="$TOKEN" SN_HOLDOUT_REPO='http://example.invalid/x.git'); rc=$?
[ "$rc" = 1 ] || no "a non-GitHub https URL must FAIL, got $rc"

[ -z "$(ls -A "$T/tmp")" ] || no 'temporary files were left behind'

if [ "$fails" -ne 0 ]; then echo "FAIL: $fails hold-out check control(s)"; exit 1; fi
echo 'PASS: hold-out check is NOT RUN without access, follows the private checks, and leaks nothing'
