MISE ?= $(call which,MISE,mise)
$(call make-lazy,MISE)

# Tool bin dirs of the installed mise tools (applied by misc.path.inc.mk)
PATH_MISE ?=
ifneq (MISE_NOT_FOUND,$(MISE))
ifneq (,$(wildcard mise.toml .mise.toml .tool-versions))
PATH_MISE += $(shell $(MISE) bin-paths 2>/dev/null | $(TR) '\n' ' ')
endif
endif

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
