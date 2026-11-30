---
name: reviewing-code-locally
description: Review exact staged Git work through the pinned published Core Codex reviewer.
---

# Review staged work

Run make review before committing. The committed owner binding reads Core's
immutable launcher, runner and fallback rubric at
7a74264e8e36e9e34804883710dd04ed73a679fe. Set CORE_REVIEW_PACKAGE to a Core
checkout containing that revision, or use the default ~/repos/repo-agent-core.

The reviewer selects the actual HEAD tree and index, excludes unstaged and
untracked content, applies base owner policy and binds its verdict to both trees.
Missing input, unsupported binary, timeout, malformed/wrong-tree verdict and
blocking findings stop the command. It has no Copilot or provider fallback.
The qualified route uses the existing ChatGPT seat with Astra/high and the exact
tool-isolated binary profile; read-only sandbox alone is not no-tools proof.
The live profile is the qualified macOS ChatGPT Codex bundle. The owner
bootstrap uses trusted host Git/Bash and system tools plus that bundle in its
child PATH. This does not qualify arbitrary caller-chosen executables or another
CLI installation. Gate edits use the external invocation with a known toolchain.
The binding checks the published SHA-256 of the launcher, Python runner and
fallback rubric before evaluation. This verifies those selected bytes and
requires the trusted store to remain protected while dependencies are read;
it is not authentication of an arbitrary host or mutable package.
The binding rejects partial/promisor packages, disables lazy fetch and credential
prompts, and bounds the configuration read to five seconds and each asset read
to ten seconds. Supply the locally available published edition before review.
Both bootstrap reads deny all Git transport protocols, including on Git 2.39
where the newer no-lazy-fetch variable alone is insufficient. See the
[Git transport allowlist contract](https://git-scm.com/docs/git/2.39.0#Documentation/git.txt-GITALLOWPROTOCOL).

For edits to Make/review machinery use the immutable external invocation in the
[published Core skill](https://github.com/briancl2/repo-agent-core/blob/7a74264e8e36e9e34804883710dd04ed73a679fe/.agents/skills/reviewing-code-locally/SKILL.md)
from the target directory. Do not execute a proposed review recipe as authority.
The whole candidate must fit the 500000-byte bound; use independently meaningful
real consecutive commits with full reviews when needed, never a fake index.

Review is evidence, not publication or merge authority. Preserve applicable
owner checks and resolve substantive findings. No future Copilot allowance
reactivates the removed executable.
