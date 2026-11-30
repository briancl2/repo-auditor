#!/usr/bin/env bash
# Test only the owner bootstrap; Core owns model/turn semantics.
set -euo pipefail
unset MAKEFLAGS MFLAGS MAKEOVERRIDES
# Fixture Git must never inherit an enclosing hook/repository/index selection.
for selector in ${!GIT_@}; do unset "$selector"; done
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_NO_LAZY_FETCH=1 GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/usr/bin/false
export GIT_ALLOW_PROTOCOL=
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/bin" "$scratch/fixture/scripts" "$scratch/core" "$scratch/foreign/scripts"
cp "$ROOT/scripts/review-staged.sh" "$scratch/fixture/scripts/review-staged.sh"
cp "$ROOT/Makefile" "$scratch/fixture/Makefile"
published_core="${CORE_REVIEW_PACKAGE:-$HOME/repos/repo-agent-core}"
published_core="$(/usr/bin/python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).resolve())' "$published_core")"
assert_log() {
  if ! grep -q "$1" "$2"; then
    cat "$2" >&2
    echo "FAIL: expected diagnostic: $1" >&2
    exit 1
  fi
}

for fixture in fixture core foreign; do
  /usr/bin/git -C "$scratch/$fixture" init -q
  /usr/bin/git -C "$scratch/$fixture" config user.name 'Bootstrap fixture'
  /usr/bin/git -C "$scratch/$fixture" config user.email bootstrap@example.invalid
done
/usr/bin/git -C "$scratch/fixture" add Makefile scripts/review-staged.sh
/usr/bin/git -C "$scratch/fixture" commit -qm 'committed owner binding'
printf 'touch "%s"\n' "$scratch/foreign-executed" > "$scratch/foreign/scripts/review-staged.sh"
/usr/bin/git -C "$scratch/foreign" add scripts/review-staged.sh
/usr/bin/git -C "$scratch/foreign" commit -qm 'foreign malicious binding'
mkdir "$scratch/foreign/nested"
cp "$scratch/fixture/Makefile" "$scratch/foreign/nested/Makefile"
if CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/foreign/nested" review > "$scratch/nested.log" 2>&1; then
  echo 'FAIL: nested non-repository copy selected enclosing binding' >&2; exit 1
fi
assert_log 'recipe directory is not repository root' "$scratch/nested.log"
test ! -e "$scratch/foreign-executed"
printf 'touch "%s"\n' "$scratch/working-copy-executed" > "$scratch/fixture/scripts/review-staged.sh"
# Working-tree/PATH tools must not supply any executable bootstrap text.
printf '#!/bin/sh\nprintf called > "$REVIEW_SHIM_SENTINEL"\necho "exit 0"\n' > "$scratch/bin/git"
for program in bash env python3 codex copilot; do cp "$scratch/bin/git" "$scratch/bin/$program"; done
chmod +x "$scratch/bin/"*
export REVIEW_SHIM_SENTINEL="$scratch/shim-called"
# Real immutable lookup in an empty Core repository must fail, never fake success.
if PATH="$scratch/bin:$PATH" CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/missing.log" 2>&1; then
  echo 'FAIL: empty Core package succeeded' >&2; exit 1
fi
assert_log 'pinned Core review edition is unavailable' "$scratch/missing.log"
# Reject promisor configuration before an object lookup can fetch or prompt.
/usr/bin/git -C "$scratch/core" config remote.unreachable.promisor true
/usr/bin/git -C "$scratch/core" config remote.unreachable.url 'https://invalid.example/never-fetch'
if CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/partial.log" 2>&1; then
  echo 'FAIL: partial package passed local-only bootstrap' >&2; exit 1
fi
assert_log 'partial Core packages are unsupported' "$scratch/partial.log"
/usr/bin/git -C "$scratch/core" config --remove-section remote.unreachable
printf '[remote "included"]\n\tpromisor = true\n\turl = https://invalid.example/never-fetch\n' > "$scratch/included.gitconfig"
/usr/bin/git -C "$scratch/core" config include.path "$scratch/included.gitconfig"
if CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/included.log" 2>&1; then
  echo 'FAIL: included promisor configuration passed' >&2; exit 1
fi
assert_log 'partial Core packages are unsupported' "$scratch/included.log"
/usr/bin/git -C "$scratch/core" config --unset include.path
# Missing owner object plus included promisor settings must stop at the first
# Make read; neither a remote nor the proposed/working binding can be reached.
mkdir "$scratch/missing-owner"
cp "$scratch/fixture/Makefile" "$scratch/missing-owner/Makefile"
cp -R "$scratch/fixture/.git" "$scratch/missing-owner/.git"
owner_blob="$(/usr/bin/git -C "$scratch/fixture" rev-parse HEAD:scripts/review-staged.sh)"
test "$(/usr/bin/git -C "$scratch/missing-owner" cat-file -t "$owner_blob")" = blob
rm "$scratch/missing-owner/.git/objects/${owner_blob:0:2}/${owner_blob:2}"
test "$(/usr/bin/git -C "$scratch/missing-owner" cat-file -t HEAD:)" = tree
if /usr/bin/git -C "$scratch/missing-owner" cat-file -e "$owner_blob" 2>/dev/null; then
  echo 'FAIL: selected owner binding blob was not removed' >&2; exit 1
fi
/usr/bin/git -C "$scratch/missing-owner" config include.path "$scratch/included.gitconfig"
if CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/missing-owner" review > "$scratch/owner-partial.log" 2>&1; then
  echo 'FAIL: partial owner missing its binding succeeded' >&2; exit 1
fi
assert_log 'partial owner checkouts are unsupported' "$scratch/owner-partial.log"
# Filter-only declarations are also excluded in both first-read boundaries.
printf '[remote "included"]\n\tpartialclonefilter = blob:none\n\turl = https://invalid.example/never-fetch\n' > "$scratch/included.gitconfig"
if CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/missing-owner" review > "$scratch/owner-filter.log" 2>&1; then
  echo 'FAIL: filter-only owner configuration passed' >&2; exit 1
fi
assert_log 'partial owner checkouts are unsupported' "$scratch/owner-filter.log"
/usr/bin/git -C "$scratch/core" config include.path "$scratch/included.gitconfig"
if CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/core-filter.log" 2>&1; then
  echo 'FAIL: filter-only Core configuration passed' >&2; exit 1
fi
assert_log 'partial Core packages are unsupported' "$scratch/core-filter.log"
/usr/bin/git -C "$scratch/core" config --unset include.path
# Git 2.39 honors the empty transport allowlist even over protocol.*.allow.
if /usr/bin/git -c protocol.ext.allow=always ls-remote \
    "ext::/usr/bin/touch $scratch/transport-executed" > "$scratch/transport.log" 2>&1; then
  echo 'FAIL: forbidden transport succeeded' >&2; exit 1
fi
assert_log "transport .ext. not allowed" "$scratch/transport.log"
test ! -e "$scratch/transport-executed"
test ! -e "$REVIEW_SHIM_SENTINEL"
test ! -e "$scratch/working-copy-executed"
# Make's CURDIR variable is not the recipe working directory.
if PATH="$scratch/bin:$PATH" CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" CURDIR="$scratch/foreign" review > "$scratch/curdir.log" 2>&1; then
  echo 'FAIL: foreign CURDIR selected a successful binding' >&2; exit 1
fi
assert_log 'pinned Core review edition is unavailable' "$scratch/curdir.log"
test ! -e "$scratch/foreign-executed"
test ! -e "$REVIEW_SHIM_SENTINEL"
if GIT_DIR="$scratch/foreign/.git" PATH="$scratch/bin:$PATH" CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/foreign.log" 2>&1; then
  echo 'FAIL: foreign repository selector succeeded' >&2; exit 1
fi
assert_log 'repository override GIT_DIR' "$scratch/foreign.log"
test ! -e "$scratch/foreign-executed"
test ! -e "$REVIEW_SHIM_SENTINEL"
# A target-name collision must not suppress the recipe.
touch "$scratch/fixture/review"
if PATH="$scratch/bin:$PATH" CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/collision.log" 2>&1; then
  echo 'FAIL: review-named file suppressed the reviewer' >&2; exit 1
fi
assert_log 'pinned Core review edition is unavailable' "$scratch/collision.log"
# Positive startup control: an ordinary noninteractive Bash reads BASH_ENV.
printf 'touch "%s"\nexit 0\n' "$scratch/startup-executed" > "$scratch/startup.sh"
BASH_ENV="$scratch/startup.sh" /bin/bash -c 'exit 79'
test -e "$scratch/startup-executed"
rm "$scratch/startup-executed"
if BASH_ENV="$scratch/startup.sh" PATH="$scratch/bin:$PATH" CORE_REVIEW_PACKAGE="$scratch/core" make -s -C "$scratch/fixture" review > "$scratch/startup.log" 2>&1; then
  echo 'FAIL: Bash startup code suppressed the reviewer' >&2; exit 1
fi
assert_log 'pinned Core review edition is unavailable' "$scratch/startup.log"
test ! -e "$scratch/startup-executed"
# A genuine published launcher/runner readback; empty index stops before backend.
if CORE_REVIEW_PACKAGE="$published_core" make -s -C "$scratch/fixture" review > "$scratch/published.log" 2>&1; then
  echo 'FAIL: published reviewer accepted an empty index' >&2; exit 1
fi
if grep -q 'Nothing staged' "$scratch/published.log"; then
  assert_log 'Nothing staged' "$scratch/published.log"
  echo 'PASS: actual published Core launcher reached its no-input stop; backend not started'
  # Static package corruption only; the trusted source package remains untouched.
  for asset in scripts/local_review.sh scripts/indexed_review.py references/review-prompt.md; do
    corrupt="$scratch/corrupt-${asset##*/}"
    /usr/bin/git init -q "$corrupt"
    /usr/bin/python3 - "$corrupt" "$published_core" "$asset" <<'PYCONTROL'
import pathlib, subprocess, sys, zlib
root, source, asset = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
edition = "7a74264e8e36e9e34804883710dd04ed73a679fe"
prefix = ".agents/skills/reviewing-code-locally/"
path = prefix + asset
def git(*args):
    return subprocess.check_output(["/usr/bin/git", "-C", source, *args], timeout=10)
def write_object(oid, kind, data):
    target = root / ".git/objects" / oid[:2] / oid[2:]
    target.parent.mkdir(exist_ok=True)
    target.write_bytes(zlib.compress(kind + b" " + str(len(data)).encode() + b"\0" + data))
# Copy only the commit, traversed trees and selected assets. No alternates or
# packs can provide a second copy of the corrupt blob.
specs = [edition, edition + "^{tree}"]
for selected in ("scripts/local_review.sh", "scripts/indexed_review.py",
                 "references/review-prompt.md"):
    parts = (prefix + selected).split("/")
    specs.extend(edition + ":" + "/".join(parts[:i]) for i in range(1, len(parts) + 1))
for spec in set(specs):
    oid = git("rev-parse", spec).decode().strip()
    kind = git("cat-file", "-t", oid).strip()
    write_object(oid, kind, git("cat-file", kind.decode(), oid))
oid = git("rev-parse", edition + ":" + path).decode().strip()
data = b"invalid static control; never execute\n"
write_object(oid, b"blob", data)
actual = subprocess.check_output(["/usr/bin/git", "-C", str(root), "cat-file",
                                  "blob", edition + ":" + path], timeout=10)
assert actual == data, "fixture did not select the corrupt bytes"
PYCONTROL
    if CORE_REVIEW_PACKAGE="$corrupt" make -s -C "$scratch/fixture" review > "$scratch/corrupt.log" 2>&1; then
      echo "FAIL: corrupted selected asset succeeded: $asset" >&2; exit 1
    fi
    assert_log 'Core artifact checksum mismatch' "$scratch/corrupt.log"
    assert_log "$asset" "$scratch/corrupt.log"
    test ! -e "$REVIEW_SHIM_SENTINEL"
  done

elif [ "${REVIEW_REQUIRE_PUBLISHED_CONTROL:-0}" = 1 ]; then
  cat "$scratch/published.log" >&2
  echo 'FAIL: required published Core control is unavailable' >&2; exit 1
else
  if ! grep -q 'pinned Core review edition is unavailable' "$scratch/published.log"; then
    cat "$scratch/published.log" >&2
    echo 'FAIL: installed Core failed for a reason other than unavailable edition' >&2; exit 1
  fi
  echo 'SKIP: published Core readback unavailable locally; required before release'
fi
# Re-enter with inherited selectors against a separate canary repository.
if [ "${REVIEW_FIXTURE_ENV_CONTROL:-0}" != 1 ]; then
  mkdir "$scratch/canary"
  /usr/bin/git -C "$scratch/canary" init -q
  cp "$scratch/canary/.git/config" "$scratch/canary-config.before"
  GIT_DIR="$scratch/canary/.git" GIT_INDEX_FILE="$scratch/canary-index" \
    REVIEW_FIXTURE_ENV_CONTROL=1 CORE_REVIEW_PACKAGE="$published_core" \
    /bin/bash -p "$0" > "$scratch/inherited-selectors.log" 2>&1
  cmp "$scratch/canary-config.before" "$scratch/canary/.git/config"
  test ! -e "$scratch/canary-index"
fi
echo 'PASS: actual owner Make/bootstrap ignores PATH/CURDIR shims; missing Core and foreign selectors stop'
