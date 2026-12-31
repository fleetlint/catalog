# Task-runner contract for a repository without code: check is what the git hooks and CI run.
# Add fmt, lint and test when there is something to format, lint or test.
SHELL := bash
.SHELLFLAGS := -euo pipefail -c
.DEFAULT_GOAL := check-fast

.PHONY: help audit check-fast check

help: ## list targets
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F':.*##' '{printf "  %-12s %s\n", $$1, $$2}'

audit: ## secrets in the history
	gitleaks git --no-banner .

check-fast: ## before every commit
	fleetlint check --fail-on error

check: audit ## definition of green
	fleetlint check --fail-on error
