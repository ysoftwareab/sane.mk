MISE ?= $(call which,MISE,mise)
$(call make-lazy,MISE)

# Bin dirs of the installed tools (applied by misc.path.inc.mk).
# Runs the mise binary, so it must only be expanded at its own step in
# misc.path.inc.mk, after Homebrew and aqua, which may install mise. No
# `ifneq ... $(MISE)` here: that would look mise up before PATH is built.
# Expanded once per make call, `mise bin-paths` is not free (~35ms).
PATH_MISE ?=
ifneq (,$(wildcard mise.toml .mise.toml .tool-versions))
PATH_MISE += $(if $(filter-out MISE_NOT_FOUND,$(MISE)),$(shell $(MISE) bin-paths 2>/dev/null))
endif
$(call make-lazy-once,PATH_MISE)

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
ifneq (,$(wildcard mise.toml .mise.toml .tool-versions))
	$(MISE) install
else
	:
endif


.PHONY: deps/upgrade/mise
deps/upgrade/mise:
ifneq (,$(wildcard mise.toml .mise.toml .tool-versions))
	$(MISE) upgrade
else
	:
endif
