# No trust prompt, no interactive questions, tools must match the lock.
# Set before any mise call below, so every mise run from make inherits them.
export MISE_TRUSTED_CONFIG_PATHS := $(CURDIR)
export MISE_YES := 1
export MISE_LOCKED := 1

MISE ?= $(call which,MISE,mise)
$(call make-lazy,MISE)
MISE_ENABLED = $(wildcard mise.toml .mise.toml .tool-versions)

# Bin dirs of the installed tools (applied by misc.path.inc.mk).
# Runs the mise binary, so it must only be expanded at its own step in
# misc.path.inc.mk, after Homebrew and aqua, which may install mise. No
# `ifneq ... $(MISE)` here: that would look mise up before PATH is built.
# Expanded once per make call, `mise bin-paths` is not free (~35ms).
PATH_MISE ?=
ifneq (,$(MISE_ENABLED))
PATH_MISE += $(if $(filter-out MISE_NOT_FOUND,$(MISE)),$(shell $(MISE) bin-paths 2>/dev/null))
endif
$(call make-lazy-once,PATH_MISE)

DEFAULT_FILES_FILTER_OUT += \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | $(GREP) -e "mise.lock$$") \

# ------------------------------------------------------------------------------

.PHONY: debug/mise
debug/mise:
	$(ECHO)
	$(ECHO_DO) "Debug mise..."
	$(ECHO) "MISE=$(MISE)"
	$(ECHO) "PATH_MISE=$(PATH_MISE)"
	set -x && $(MISE) --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/mise
deps/gitignore/mise:
	:


.PHONY: deps/mise
deps/mise:
ifneq (,$(MISE_ENABLED))
	$(MISE) install
else
	:
endif


.PHONY: deps/upgrade/mise
deps/upgrade/mise:
ifneq (,$(MISE_ENABLED))
	$(MISE) upgrade
else
	:
endif
