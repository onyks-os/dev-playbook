# ---------------------------------------------------------------------------
# generic.mk — placeholder implementation of the lang-* target contract.
#
# Every target below is a no-op that announces itself. Replace each body with
# the real command for your toolchain; the rest of the Makefile, the CI
# workflows, and `make verify` will then work unchanged.
#
# Contract:
#   lang-setup             bootstrap the dev environment
#   lang-lint              lint, format-check, and type-check the source
#   lang-format            auto-format and auto-fix
#   lang-test              fast unit tests, no privileges
#   lang-test-integration  integration tests
#   lang-fuzz              property-based / fuzz tests
#   lang-audit             dependency vulnerability scan
#   lang-build             produce artifacts into $(DIST_DIR)
#   lang-clean             remove language-specific caches and artifacts
# ---------------------------------------------------------------------------

.PHONY: lang-setup lang-lint lang-format lang-test lang-test-integration lang-fuzz lang-audit lang-build lang-clean

define _todo
	@echo "==> [$(PROJECT_SHORT)] $(1): not implemented yet — see make/generic.mk  # TODO(template)"
endef

lang-setup:
	@command -v python3 >/dev/null || { echo "python3 is required (the review-gate hook)"; exit 1; }

# The hook is the only code; plugin and skill shape are checked by the tests.
lang-lint:
	@python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' hooks/review-gate.py

lang-format:
	@true

lang-test:
	@tests/run-tests.sh

# Runs real agents on your credential and costs money: by hand, not in CI.
lang-test-integration:
	claude plugin eval . --no-publish --judge-model sonnet

lang-fuzz:
	$(call _todo,fuzz)

# No dependencies beyond the Python standard library and gh.
lang-audit:
	@true

# What `make release-artifacts` must leave in dist/ (see make/release.mk).
RELEASE_EXPECT := *.tar.gz

lang-build:
	@mkdir -p $(DIST_DIR)
	@git archive --format=tar.gz --prefix=$(PROJECT_DIST)-$(VERSION)/ -o $(DIST_DIR)/$(PROJECT_DIST)-$(VERSION).tar.gz HEAD

lang-clean:
	@true
