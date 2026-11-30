#!/usr/bin/env bash
# Owner binding to an immutable, independently maintained Core review edition.
set -euo pipefail
for selector in GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_INDEX_FILE GIT_NAMESPACE; do
    if [ -n "${!selector:-}" ]; then
        echo "Review stopped: repository override $selector is outside this owner entry" >&2
        exit 1
    fi
done
core="${CORE_REVIEW_PACKAGE:-$HOME/repos/repo-agent-core}"
edition=7a74264e8e36e9e34804883710dd04ed73a679fe
review_path="/usr/bin:/bin:/usr/sbin:/sbin:/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS"
# Verify the selected published assets before evaluation. The store must remain
# protected while the launcher reads its separately verified dependencies.
if ! program=$(/usr/bin/python3 -I -B -c 'import hashlib, subprocess, sys
expected = {".agents/skills/reviewing-code-locally/scripts/local_review.sh":"d0669f7709d181454078c68bd304cd06f9c542aadbf3ee5d1c70dfb5f34b3789",".agents/skills/reviewing-code-locally/scripts/indexed_review.py":"32f2574aea4f339f5bea1dd74cce4ce3e53a5e237f35e5ba484e3197ce1b296a",".agents/skills/reviewing-code-locally/references/review-prompt.md":"f16d867920fb45844f7400a4f65079a7da1ef128cfa727cd9c22f0663d214d81"}
assets = {}
environment = {"PATH": "/usr/bin:/bin", "GIT_CONFIG_NOSYSTEM": "1",
               "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_NO_LAZY_FETCH": "1",
               "GIT_TERMINAL_PROMPT": "0", "GIT_ASKPASS": "/usr/bin/false",
               "GCM_INTERACTIVE": "never", "GIT_ALLOW_PROTOCOL": ""}
try:
    config = subprocess.run(
        ["/usr/bin/git", "-C", sys.argv[1], "config", "--includes", "--get-regexp",
         r"^(extensions\.partialclone|remote\..*\.(promisor|partialclonefilter))$"],
        env=environment, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=5)
except (OSError, subprocess.TimeoutExpired):
    sys.exit("Review stopped: Core package configuration is unavailable")
if config.returncode == 0:
    sys.exit("Review stopped: partial Core packages are unsupported; supply local published objects")
if config.returncode != 1:
    sys.exit("Review stopped: pinned Core review edition is unavailable")
for path, digest in expected.items():
    try:
        data = subprocess.check_output(
            ["/usr/bin/git", "--no-replace-objects", "-C", sys.argv[1],
             "cat-file", "blob", sys.argv[2] + ":" + path],
            env=environment, stderr=subprocess.DEVNULL, timeout=10)
    except (OSError, subprocess.CalledProcessError, subprocess.TimeoutExpired):
        sys.exit("Review stopped: pinned Core review edition is unavailable")
    if hashlib.sha256(data).hexdigest() != digest:
        sys.exit("Review stopped: Core artifact checksum mismatch: " + path)
    assets[path] = data
sys.stdout.buffer.write(assets[".agents/skills/reviewing-code-locally/scripts/local_review.sh"])
' "$core" "$edition"); then
    exit 1
fi
PATH="$review_path" /bin/bash -p -c "$program" -- "$core" "$edition"
