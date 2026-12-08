AQUA ?= $(call which,AQUA,aqua)
$(call make-lazy,AQUA)

# NOTE same default as `aqua root-dir`, computed without spawning a shell
AQUA_ROOT_DIR ?= $(XDG_DATA_HOME)/aquaproj-aqua
AQUA_BIN = $(AQUA_ROOT_DIR)/bin

PATH_AQUA ?=
ifneq (AQUA_NOT_FOUND,$(AQUA))
ifneq (,$(wildcard aqua.yaml))
PATH_AQUA += $(AQUA_BIN)
endif
endif

DEFAULT_FILES_FILTER_OUT += \
	$(shell $(GIT_LS) | $(GREP) -e "aqua-checksums\.json$$") \

# ------------------------------------------------------------------------------

.PHONY: debug/aqua
debug/aqua:
	$(ECHO)
	$(ECHO_DO) "Debug aqua..."
	$(ECHO) "AQUA=$(AQUA)"
	$(ECHO) "AQUA_BIN=$(AQUA_BIN)"
	set -x && $(AQUA) --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/aqua
deps/gitignore/aqua:
	:


.PHONY: deps/aqua
deps/aqua:
ifneq (,$(wildcard aqua.yaml))
	$(AQUA) install
else
	:
endif


.PHONY: deps/upgrade/aqua
deps/upgrade/aqua:
ifneq (,$(wildcard aqua.yaml))
	$(AQUA) update
	$(AQUA) install
ifneq (,$(wildcard aqua-checksums.json))
	$(AQUA) update-checksum --prune
endif
else
	:
endif
