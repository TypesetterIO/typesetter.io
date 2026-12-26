# Task runner for the typesetter.io site.
# Run "make" or "make help" for the target list.

SHELL := /bin/sh
.DEFAULT_GOAL := help

##@ Help

.PHONY: help
help: ## List the available targets
	@awk 'BEGIN {FS = ":.*## "} \
		/^##@ / { printf "\n%s\n", substr($$0, 5); next } \
		/^[a-zA-Z0-9_-]+:.*## / { printf "  %-16s %s\n", $$1, $$2 }' \
		$(MAKEFILE_LIST)

##@ Setup

.PHONY: install
install: ## Install the locked dependencies
	vp install --frozen-lockfile

##@ Development

.PHONY: dev
dev: ## Vite dev server (does not return; for the developer, the agent never runs this)
	vp run dev

.PHONY: preview
preview: ## Serve dist/ (does not return; for the developer, the agent never runs this)
	vp run preview

.PHONY: build
build: ## Production build in dist/
	vp run build

##@ Checks

.PHONY: ci
ci: lint build ## Every check: lint-github, lint-js, build, in order

.PHONY: lint
lint: lint-github lint-js ## Every lint check, changing no files

.PHONY: lint-github
lint-github: ## Audit the GitHub Actions workflows and Dependabot config
	docker compose --progress quiet -f .tools/compose.yaml run --rm zizmor --quiet .

.PHONY: lint-js
lint-js: ## Format and lint check on HTML, JS, CSS, Markdown, YAML, JSON
	vp run check

.PHONY: lint-fix
lint-fix: ## Apply format and lint fixes
	vp check --fix
