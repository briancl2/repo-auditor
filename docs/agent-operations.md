# Agent and runtime operations

This is a descriptive inventory of the retained audit product. It does not
create a second owner route. Delivery authority remains the owner issue,
`AGENTS.md`, `.agents/skills/repo-auditor-owner-settlement/SKILL.md`, and live
GitHub settlement evidence.

## Runtime entrypoints

| Surface | Role |
|---|---|
| `Makefile` | Native audit, validation, review, and test commands |
| `scripts/repo-auditor.sh` | Deterministic audit entrypoint |
| `.agents/skills/pre-scanning/` | Bounded pre-scan implementation |
| `scripts/assemble_ds_results.py` | DS/AS detector bundle runner |
| `scripts/score-audit-dimensions.sh` | Five-dimension bounded scorecard |
| `scripts/score-operation.sh` | Audit-output quality check, not owner authority |
| `scripts/operation-guard.sh` | Read-only target and concurrency guard |
| `scripts/closure_identity.py` | Local/CI run identity evidence |
| `scripts/validate_owner_convergence.py` | Cached-index owner convergence guard |

The deterministic detectors live under `scripts/detect-*.sh`; supporting
signature documentation lives under `detection-signatures/`. The inventory and
graduation status of the currently graduated/retained detector subset are in
`docs/detector-graduation-ledger.md`.

## Deep-mode agents

Owner decision, November 29, 2026:
[issue #231](https://github.com/briancl2/repo-auditor/issues/231) applies Brian's
direction to retire low-value Copilot functions and replace high-value functions
with Codex. This owner found no selected semantic workload for the optional
six-domain pass and chose retirement. Brian subsequently commissioned completion
of #231, explicitly including settlement of this legacy executable. Its former
opt-in capability is intentionally withdrawn; retaining deterministic target
signatures is a separate supported duty. This decision is independent of the
availability of a provider or future Copilot allowance.

The retained `.agents/*.agent.md` files are historical domain instructions,
not a live dispatch surface. The Copilot deep runner is retired and exits 69
before target/output activity. A real selected semantic workload would need
its own owner-qualified route; no future allowance reactivates this runner.

The retained skills are:

- `.agents/skills/pre-scanning/` for deterministic target inventory;
- `.agents/skills/detection-signatures/` for signature semantics;
- `.agents/skills/scoring/` for bounded audit scoring;
- `.agents/skills/reviewing-code-locally/` for staged-diff review; and
- `.agents/skills/repo-auditor-owner-settlement/` for the one repository-change
  lifecycle route.

## Shared-core consumers

The exact compatible repo-agent-core baseline is
`9da7b41b83a10b9fd71ad24b0529a50425a8d373`. The retained direct exports and
caller tokens are frozen in `docs/live-capability-inventory.md`.

- `scripts/validate-floor-receipt.sh` and
  `scripts/compare-scorecards.sh` remain exact copied bytes.
- `schemas/FINDINGS.schema.json` and `schemas/SCORECARD.schema.json` remain
  owner-extended compatible bytes unchanged from the repo-auditor rollback
  base.
- `schemas/OPPORTUNITIES.schema.json` and
  `schemas/OPTIMIZATION_SCORECARD.schema.json` remain exact shared bytes.
- `make install-hooks` is an explicit foreground call to the core installer; it
  is not a runtime link or background updater.

## Tests, fixtures, and privacy

`tests/test-*.sh` is the native suite. `tests/fixtures/` contains deterministic
audit fixtures, not active owner state. Fixture references to plans, work
directories, closeout artifacts, Spec Kit paths, or Issue #164 vocabulary are
detector inputs only; they do not reactivate those local lifecycle families.

Ordinary-task fixtures use the compact update, terminal, coordinator, and
sparse-continuation behavior in `AGENTS.md`. They intentionally carry no
campaign-runtime payload. AS-25 remains scoped to runtime-improvement claims,
AS-26 to failures diverted from direct owner repair, and AS-43 to capability
placement or authority-overclaim material.

`config/policy.yaml` is a target-native quality-gate classification input.
`.gitignore` excludes generated audit/work noise. Installed harness discovery
for skills, agents, instructions, and prompts is count-only: validators must not
emit private names or content.

## Review and recovery

`make review` loads the committed owner binding, which reads the immutable Core
launcher/runner at 7a74264e8e36e9e34804883710dd04ed73a679fe. It reviews exact
HEAD/index objects under base policy, excludes working-tree residue and fails
closed on missing/wrong verdict, timeout, unsupported binary or blocking findings.
It is review evidence, not merge authority. See the local reviewing-code-locally
skill for external review of changes to this binding.

Recovery for an owner change is ordinary Git revert from the owner PR. Audit
target recovery is out of scope because repo-auditor never mutates targets.
