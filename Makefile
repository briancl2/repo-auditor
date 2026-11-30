.PHONY: review audit audit-deep audit-quick audit-snapshot measure-dual-inventory-cap-curve token-efficiency-measure test validate validate-owner-convergence help install-hooks check

TARGET ?= .
OUTPUT_DIR ?= audit_output
SNAPSHOT_DIR ?= $(OUTPUT_DIR).clean-head-snapshot
SOURCE_PACK ?= tests/fixtures/token-efficiency-measurement-pilot/source-pack.json
OWNER_CONVERGENCE_BASE_REF ?= e8b42763eb3e323d0e0238e84fe81c4c87898627
CORE_BASELINE_REF ?= 9da7b41b83a10b9fd71ad24b0529a50425a8d373

help:
	@echo "repo-auditor — read-only repository health scorer"
	@echo ""
	@echo "  make audit TARGET=<path>       Standard deterministic audit"
	@echo "  make audit-snapshot TARGET=<path> OUTPUT_DIR=<dir> SNAPSHOT_DIR=<dir>"
	@echo "  make audit-quick TARGET=<path> Quick pre-scan only"
	@echo "  make audit-deep TARGET=<path>  Retired: nonzero Make status; direct script exits 69"
	@echo "  make check                     Pre-commit + convergence gate"
	@echo "  make test                      Run all tests"
	@echo "  make validate                  Validate schemas"
	@echo "  make validate-owner-convergence"
	@echo "  make review                    Review the staged diff"

review:
	@set -eu; program="$$(/usr/bin/python3 -I -B -c 'import os,subprocess,sys; \
environment={"PATH":"/usr/bin:/bin","GIT_CONFIG_NOSYSTEM":"1","GIT_CONFIG_GLOBAL":"/dev/null","GIT_NO_LAZY_FETCH":"1","GIT_TERMINAL_PROMPT":"0","GIT_ASKPASS":"/usr/bin/false","GCM_INTERACTIVE":"never","GIT_ALLOW_PROTOCOL":""}; \
root=subprocess.check_output(["/usr/bin/git","rev-parse","--show-toplevel"],env=environment,timeout=5).decode().rstrip("\n"); \
sys.exit("Review stopped: recipe directory is not repository root") if os.path.realpath(root) != os.path.realpath(os.getcwd()) else None; \
config=subprocess.run(["/usr/bin/git","config","--includes","--get-regexp",r"^(extensions\.partialclone|remote\..*\.(promisor|partialclonefilter))$$"],env=environment,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=5); \
sys.exit("Review stopped: partial owner checkouts are unsupported") if config.returncode == 0 else None; \
sys.exit("Review stopped: owner checkout is unavailable") if config.returncode != 1 else None; \
sys.stdout.buffer.write(subprocess.check_output(["/usr/bin/git","--no-replace-objects","cat-file","blob","HEAD:scripts/review-staged.sh"],env=environment,timeout=10))')"; /bin/bash -p -c "$$program"
# Core citation: .agents/skills/reviewing-code-locally/scripts/local_review.sh

audit:
	@echo "=== repo-auditor: Standard Mode (deterministic) ==="
	@mkdir -p $(OUTPUT_DIR)
	@bash scripts/repo-auditor.sh "$(TARGET)" "$(OUTPUT_DIR)"
	@echo "=== Audit complete. Artifacts in $(OUTPUT_DIR)/ ==="

audit-snapshot:
	@echo "=== repo-auditor: Clean HEAD Snapshot Mode ==="
	@python3 scripts/audit-clean-head-snapshot.py "$(TARGET)" "$(OUTPUT_DIR)" --snapshot-dir "$(SNAPSHOT_DIR)"
	@echo "=== Snapshot audit complete. Artifacts in $(OUTPUT_DIR)/; snapshot in $(SNAPSHOT_DIR)/ ==="

measure-dual-inventory-cap-curve:
	@python3 scripts/measure-dual-inventory-cap-curve.py "$(TARGET)" "$(OUTPUT_DIR)" --caps "$${CAPS:-200,1000,2500,5000}"

audit-deep:
	@echo "ERROR: Copilot deep dispatch retired; use the standard deterministic audit." >&2
	@exit 69

audit-quick:
	@mkdir -p $(OUTPUT_DIR)
	@bash .agents/skills/pre-scanning/scripts/pre-scan-target.sh "$(TARGET)" "$(OUTPUT_DIR)"

token-efficiency-measure:
	@mkdir -p $(OUTPUT_DIR)
	@python3 scripts/token-efficiency-measure.py --source-pack "$(SOURCE_PACK)" --output-dir "$(OUTPUT_DIR)"

test:
	@echo "=== Running auditor test suite ==="
	@python3 scripts/closure_identity.py --phase "$${CLOSURE_PHASE:-test}" --parent-command "$${PARENT_COMMAND:-make test}"
	@for t in tests/test-*.sh; do \
		echo "--- $$t ---"; bash "$$t" || exit 1; \
	done
	@echo ""
	@echo "=== All tests passed ==="

validate:
	@python3 scripts/closure_identity.py --phase "$${CLOSURE_PHASE:-validate}" --parent-command "$${PARENT_COMMAND:-make validate}"
	@for s in schemas/*.schema.json; do \
		python3 -c "import json; json.load(open('$$s'))" && echo "  ✓ $$(basename $$s)" || exit 1; \
	done

validate-owner-convergence:
	@python3 scripts/validate_owner_convergence.py \
		--repo . \
		--base-ref "$(OWNER_CONVERGENCE_BASE_REF)" \
		--core-ref "$(CORE_BASELINE_REF)" \
		$(if $(CORE_REPO),--core-repo "$(CORE_REPO)",)

install-hooks:
	@bash ~/repos/repo-agent-core/scripts/install-hooks.sh .

check:
	@bash scripts/check.sh
