# sane.mk
# Copyright (c) Andrei Neculau
# https://github.com/ysoftwareab/sane.mk
#
# Licensed under the MIT License. See LICENSE.
# version: 0.1.3

# sane.light.mk — a one-page subset of sane.mk, for projects that cannot
# vendor the whole sane.mk as a git submodule or package dependency, and
# can only copy-paste. Same target interface as sane.mk's target.std.inc.mk
# (all/deps/check/test/build/ci/clean/dist/debug/system, prehook/posthook, SANE_* aggregator
# variables, make help). Dropped: exe.*.inc.mk (tool resolution table),
# misc.*.inc.mk helpers, deps/upgrade,
# CI env plumbing, lazy variables.
#
# Usage: save this file next to your Makefile and `include sane.light.mk`,
# or paste everything below the include guard directly into your Makefile.
# Then extend the SANE_* aggregator variables (`SANE_DEPS += ...`) after
# the include/guard with your own targets; keep `noop` in the list so
# aggregators never run empty. `make help` prints every target documented
# with `##`.
#
# shortcut: one hand-maintained page, not generated; resync against
# sane.mk's target.std.inc.mk when the target interface changes.

ifndef SANE_MK_INCLUDED

# NOTE GNU Make sets SHELL to /bin/sh rather than the env ${SHELL}
SHELL := env MAKEFLAGS= MFLAGS= bash
.SHELLFLAGS := -euo pipefail -o errtrace -o functrace -c
.DEFAULT_GOAL := all
.DELETE_ON_ERROR:
.NOTPARALLEL:
.SECONDARY:
.SUFFIXES:

# silent recipes by default; `make V=1` to watch the commands
VERBOSE ?=
V ?= $(VERBOSE)
ifeq (1,$(V))
	MAKEFLAGS += --no-print-directory
else
	MAKEFLAGS += -s --no-print-directory
endif
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules

# recursion into this makefile, so sub-makes see the same targets
MAKE_DASH_F = $(MAKE) -f $(firstword $(MAKEFILE_LIST))

# resolve the first available command from a candidates list,
# GNU-prefixed variants first on macOS; usage: GREP := $(call which,GREP,ggrep grep)
which = $(shell \
	export PATH="$(PATH)"; \
	export RESULT="$$(for CMD in $(2); do 2>/dev/null command -v $${CMD} && break; done)"; \
	echo "$${RESULT:-$(1)_NOT_FOUND}")

GREP := $(call which,GREP,ggrep grep)
AWK := $(call which,AWK,gawk awk)

SANE_BUILD ?= noop
SANE_CHECK ?= noop
SANE_CLEAN ?= noop
SANE_DIST ?= noop
SANE_DEBUG ?= noop
SANE_SYSTEM ?= noop
SANE_DEPS_FILES ?= noop
SANE_DEPS_FOLDERS ?= noop
SANE_DEPS_GITIGNORE ?= noop
SANE_DEPS ?= noop deps/folders deps/files deps/gitignore
SANE_TEST ?= noop

SANE_ALL ?= noop deps check build
SANE_CI ?= noop all test

# ------------------------------------------------------------------------------

.PHONY: prehook/% posthook/%
prehook/%:
	:

posthook/%:
	:


.PHONY: all
all: prehook/all
all: ## deps, check, and build (default on plain `make`).
	$(MAKE_DASH_F) $(SANE_ALL)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps
deps: prehook/deps
deps: ## Run the targets listed in SANE_DEPS.
	$(MAKE_DASH_F) $(SANE_DEPS)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/files
deps/files: prehook/deps/files
deps/files:
	$(MAKE_DASH_F) $(SANE_DEPS_FILES)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/folders
deps/folders: prehook/deps/folders
deps/folders:
	$(MAKE_DASH_F) $(SANE_DEPS_FOLDERS)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/gitignore
deps/gitignore: prehook/deps/gitignore
deps/gitignore:
	$(MAKE_DASH_F) $(SANE_DEPS_GITIGNORE)
	$(MAKE_DASH_F) posthook/$@


.PHONY: check
check: prehook/check
check: ## Run the targets listed in SANE_CHECK.
	$(MAKE_DASH_F) $(SANE_CHECK)
	$(MAKE_DASH_F) posthook/$@


.PHONY: build
build: prehook/build
build: ## Run the targets listed in SANE_BUILD.
	$(MAKE_DASH_F) $(SANE_BUILD)
	$(MAKE_DASH_F) posthook/$@


.PHONY: test
test: prehook/test
test: ## Run the targets listed in SANE_TEST.
	$(MAKE_DASH_F) $(SANE_TEST)
	$(MAKE_DASH_F) posthook/$@


.PHONY: ci
ci: prehook/ci
ci: ## CI entrypoint: run the targets listed in SANE_CI.
	$(MAKE_DASH_F) $(SANE_CI)
	$(MAKE_DASH_F) posthook/$@


.PHONY: clean
clean: prehook/clean
clean: ## Run the targets listed in SANE_CLEAN.
	$(MAKE_DASH_F) $(SANE_CLEAN)
	$(MAKE_DASH_F) posthook/$@


.PHONY: dist
dist: prehook/dist
dist: ## Run the targets listed in SANE_DIST.
	$(MAKE_DASH_F) $(SANE_DIST)
	$(MAKE_DASH_F) posthook/$@


.PHONY: debug
debug: prehook/debug
debug: ## Debug environment and software versions.
	$(MAKE_DASH_F) $(SANE_DEBUG)
	$(MAKE_DASH_F) posthook/$@


.PHONY: system
system: prehook/system
system: ## Install system dependencies.
	$(MAKE_DASH_F) $(SANE_SYSTEM)
	$(MAKE_DASH_F) posthook/$@


.PHONY: noop
noop: ## No-op; use as the first item in the SANE_* lists.


.PHONY: force
force: ## Empty target to force file targets.


.PHONY: help
help: ## Show this help (targets documented with ##).
	@for MF in $(MAKEFILE_LIST); do $(GREP) -E '^[a-zA-Z0-9_/%.-]+:.*?## .*$$' $${MF} || true; done | \
		$(AWK) 'BEGIN {FS = ":.*?## "}; {printf "  make %-28s %s\n", $$1, $$2}'

SANE_MK_INCLUDED := 1

endif
