# Everyday tasks. The harness lives in .verify/ (see .verify/README.md); uv
# bootstraps its venv from .verify/pyproject.toml on first run.

.DEFAULT_GOAL := help
.PHONY: help test bless bless-all

help:  ## list available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  make %-8s %s\n", $$1, $$2}'

# Another compiler gets a venv of its own, so trying one never leaves the pinned
# compiler's venv holding the wrong tpy.
test:  ## build and run every example with the pinned compiler, compare outputs; TPY=/path/to/tpy-lang uses that checkout instead
ifeq ($(TPY),)
	cd .verify && uv run pytest
else
	test -f "$(abspath $(TPY))/pyproject.toml"
	cd .verify && UV_PROJECT_ENVIRONMENT=.venv-custom uv sync -q --frozen --no-install-package tpy-lang
	cd .verify && uv pip install -q --python .venv-custom -e "$(abspath $(TPY))"
	cd .verify && UV_PROJECT_ENVIRONMENT=.venv-custom TPY_CHECKOUT="$(abspath $(TPY))" uv run --no-sync pytest
endif

bless:  ## record outputs for examples that have none yet (verify them against the original first)
	cd .verify && uv run pytest --bless

bless-all:  ## re-record every output, for a compiler bump; review the diff before committing
	cd .verify && uv run pytest --bless=all
