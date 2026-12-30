.PHONY: help validate test list install link uninstall

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

validate: ## Validate skill structure, metadata, doc sync, and local links
	python3 scripts/validate_skills.py

list: ## List available skills in this repository
	./scripts/install.sh --list

install: ## Copy all skills into the default Codex skills directory
	./scripts/install.sh

link: ## Symlink all skills into the default Codex skills directory
	./scripts/install.sh --mode link

uninstall: ## Remove all repository skills from the default Codex skills directory
	./scripts/install.sh --uninstall

test: validate ## Run validation, syntax checks, and isolated installer smoke tests
	bash -n scripts/install.sh
	@set -eu; \
	TMPDIR="$$(mktemp -d)"; \
	trap 'rm -rf "$$TMPDIR"' EXIT; \
	./scripts/install.sh --list >/dev/null; \
	./scripts/install.sh --target "$$TMPDIR/dry" --dry-run >/dev/null; \
	test ! -e "$$TMPDIR/dry"; \
	./scripts/install.sh --target "$$TMPDIR/copy" --mode copy >/dev/null; \
	test -f "$$TMPDIR/copy/serenity-alpha/SKILL.md"; \
	test -f "$$TMPDIR/copy/juglar-cycle-stock-stage/SKILL.md"; \
	./scripts/install.sh --target "$$TMPDIR/link" --mode link serenity-alpha >/dev/null; \
	test -L "$$TMPDIR/link/serenity-alpha"; \
	test -f "$$TMPDIR/link/serenity-alpha/SKILL.md"; \
	./scripts/install.sh --target "$$TMPDIR/copy" --uninstall >/dev/null; \
	test ! -e "$$TMPDIR/copy/serenity-alpha"; \
	./scripts/install.sh --target "$$TMPDIR/link" --uninstall serenity-alpha >/dev/null; \
	test ! -L "$$TMPDIR/link/serenity-alpha"; \
	echo "Installer smoke tests PASSED."
