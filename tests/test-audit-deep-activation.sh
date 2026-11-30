#!/usr/bin/env bash
# Retirement is an entry boundary, not a degraded semantic audit.
set -euo pipefail
# A hook/wrapper must not select the enclosing repository for fixture Git.
for selector in ${!GIT_@}; do unset "$selector"; done
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
mkdir "$scratch/bin"
mkdir "$scratch/make"
cp "$ROOT/Makefile" "$scratch/make/Makefile"
printf '#!/bin/sh
printf called > "$AUDITOR_PROVIDER_SENTINEL"
exit 77
' > "$scratch/bin/copilot"
chmod +x "$scratch/bin/copilot"
export AUDITOR_PROVIDER_SENTINEL="$scratch/provider-called"
set +e
PATH="$scratch/bin:$PATH" bash "$ROOT/scripts/repo-auditor.sh" "$scratch/missing-target" "$scratch/no-output" --mode deep > "$scratch/direct.log" 2>&1
status=$?
set -e
test "$status" -eq 69
grep -q 'Copilot deep dispatch retired' "$scratch/direct.log"
test ! -e "$scratch/no-output"
test ! -e "$AUDITOR_PROVIDER_SENTINEL"
if PATH="$scratch/bin:$PATH" make -s -C "$scratch/make" audit-deep TARGET="$scratch/missing-target" OUTPUT_DIR="$scratch/no-make-output" > "$scratch/make.log" 2>&1; then
  echo 'FAIL: retired Make entry succeeded' >&2
  exit 1
fi
grep -q 'Copilot deep dispatch retired' "$scratch/make.log"
test ! -e "$scratch/no-make-output"
test ! -e "$AUDITOR_PROVIDER_SENTINEL"
if PATH="$scratch/bin:$PATH" make -s -C "$scratch/make" audit-deep TARGET="$scratch/missing-target" OUTPUT_DIR=--context-id > "$scratch/make-option.log" 2>&1; then
  echo 'FAIL: option-like output path bypassed Make retirement' >&2; exit 1
fi
grep -q 'Copilot deep dispatch retired' "$scratch/make-option.log"
test ! -e "$scratch/make/deep"
test ! -e "$AUDITOR_PROVIDER_SENTINEL"
# A rejected call must preserve a prior receipt and deep artifacts byte for byte.
mkdir -p "$scratch/retained/payloads"
printf 'prior receipt\n' > "$scratch/retained/AUDIT_RUN_RECEIPT.json"
printf 'prior findings\n' > "$scratch/retained/DEEP_FINDINGS.json"
printf 'prior payload\n' > "$scratch/retained/payloads/governance.md"
cp -R "$scratch/retained" "$scratch/retained-before"
set +e
PATH="$scratch/bin:$PATH" bash "$ROOT/scripts/repo-auditor.sh" "$scratch/missing-target" "$scratch/retained" --mode deep > "$scratch/retained.log" 2>&1
status=$?
set -e
test "$status" -eq 69
diff -r "$scratch/retained-before" "$scratch/retained"
if PATH="$scratch/bin:$PATH" make -s -C "$scratch/make" audit-deep TARGET="$scratch/missing-target" OUTPUT_DIR="$scratch/retained" > "$scratch/retained-make.log" 2>&1; then
  echo 'FAIL: retired Make entry accepted retained output' >&2; exit 1
fi
diff -r "$scratch/retained-before" "$scratch/retained"
test ! -e "$AUDITOR_PROVIDER_SENTINEL"
# Parse options once: an option-like context value cannot hide resolved deep mode.
set +e
PATH="$scratch/bin:$PATH" bash "$ROOT/scripts/repo-auditor.sh" "$scratch/missing-target" "$scratch/no-bypass-output" --mode deep --context-id --mode standard > "$scratch/bypass.log" 2>&1
status=$?
set -e
test "$status" -eq 69
test ! -e "$scratch/no-bypass-output"
test ! -e "$AUDITOR_PROVIDER_SENTINEL"
set +e
AUDIT_RUN_TIMEOUT=obsolete bash "$ROOT/scripts/repo-auditor.sh" "$scratch/missing-target" "$scratch/no-timeout-output" --mode deep > "$scratch/stale-timeout.log" 2>&1
status=$?
set -e
test "$status" -eq 69
grep -q 'Copilot deep dispatch retired' "$scratch/stale-timeout.log"
test ! -e "$scratch/no-timeout-output"
# Retain the standard early-failure cleanup contract and unrelated owner files.
mkdir -p "$scratch/standard/payloads"
printf stale > "$scratch/standard/DEEP_FINDINGS.json"
for domain in governance surface skill measurement improvement theater; do
  printf stale > "$scratch/standard/payloads/$domain.md"
  printf stale > "$scratch/standard/payloads/$domain-auditor.md"
done
printf preserve > "$scratch/standard/payloads/owner-note.md"
set +e
bash "$ROOT/scripts/repo-auditor.sh" "$scratch/missing-target" "$scratch/standard" > "$scratch/standard.log" 2>&1
status=$?
set -e
test "$status" -eq 2
test ! -e "$scratch/standard/DEEP_FINDINGS.json"
for domain in governance surface skill measurement improvement theater; do
  test ! -e "$scratch/standard/payloads/$domain.md"
  test ! -e "$scratch/standard/payloads/$domain-auditor.md"
done
test "$(cat "$scratch/standard/payloads/owner-note.md")" = preserve
python3 -c 'import json,sys; r=json.load(open(sys.argv[1])); assert r["status"]=="failed" and r["exit_code"]==2' "$scratch/standard/AUDIT_RUN_RECEIPT.json"
# Zero-match theater counts remain one numeric zero, not a multiline value.
mkdir -p "$scratch/theater/.agents/skills/reviewing-code-locally"
printf '# Synthetic target\n' > "$scratch/theater/AGENTS.md"
git -C "$scratch/theater" init -q
test "$(git -C "$scratch/theater" rev-parse --absolute-git-dir)" = "$(cd "$scratch/theater" && pwd -P)/.git"
set +e
bash "$ROOT/scripts/detect-automation-theater.sh" "$scratch/theater" > "$scratch/theater.log" 2>&1
set -e
grep -q 'in_log=0$' "$scratch/theater.log"
if grep -q 'syntax error in expression' "$scratch/theater.log"; then exit 1; fi
if [ "${AUDITOR_DEEP_ENV_CONTROL:-0}" != 1 ]; then
  mkdir "$scratch/canary"
  git -C "$scratch/canary" init -q
  cp "$scratch/canary/.git/config" "$scratch/canary-config.before"
  GIT_DIR="$scratch/canary/.git" GIT_INDEX_FILE="$scratch/canary-index" \
    AUDITOR_DEEP_ENV_CONTROL=1 /bin/bash -p "$0" > "$scratch/inherited.log" 2>&1
  cmp "$scratch/canary-config.before" "$scratch/canary/.git/config"
  test ! -e "$scratch/canary-index"
fi
# The surviving standard entry must also complete on a real clean target while
# removing stale deep artifacts, preserving owner output and leaving Git intact.
mkdir "$scratch/valid-target" "$scratch/completed"
printf '# Synthetic read-only target\n' > "$scratch/valid-target/AGENTS.md"
git -C "$scratch/valid-target" init -q
git -C "$scratch/valid-target" -c user.name=Fixture -c user.email=fixture@example.invalid add AGENTS.md
git -C "$scratch/valid-target" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm 'synthetic standard target'
printf stale > "$scratch/completed/DEEP_FINDINGS.json"
printf preserve > "$scratch/completed/owner-note.md"
python3 - "$ROOT" "$scratch" <<'PYSTANDARD'
import hashlib, json, os, pathlib, signal, subprocess, sys
root, scratch = map(pathlib.Path, sys.argv[1:])
target = scratch / "valid-target"
def snapshot():
    return {str(p.relative_to(target)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in target.rglob("*") if p.is_file()}
before = snapshot()
with (scratch / "completed.log").open("w") as log:
    process = subprocess.Popen(
        ["make", "-s", "-C", str(root), "audit", "TARGET=" + str(target),
         "OUTPUT_DIR=" + str(scratch / "completed")],
        env={**os.environ, "PATH": str(scratch / "bin") + ":" + os.environ["PATH"]},
        stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
    try:
        status = process.wait(timeout=90)
    except subprocess.TimeoutExpired:
        try:
            os.killpg(process.pid, signal.SIGTERM)
            process.wait(timeout=5)
        except (ProcessLookupError, subprocess.TimeoutExpired):
            pass
        finally:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            process.wait()
        raise AssertionError("standard audit fixture exceeded its 90-second bound")
assert status == 0, (scratch / "completed.log").read_text()
assert before == snapshot(), "standard audit changed the target"
receipt = json.loads((scratch / "completed/AUDIT_RUN_RECEIPT.json").read_text())
assert receipt["status"] == "completed" and receipt["exit_code"] == 0, receipt
assert not (scratch / "completed/DEEP_FINDINGS.json").exists()
assert (scratch / "completed/owner-note.md").read_text() == "preserve"
assert not (scratch / "provider-called").exists()
PYSTANDARD
echo 'PASS: direct/Make deep entry retired before scan, output or provider'
