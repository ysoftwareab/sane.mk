EDITORCONFIG_CHECKER ?= $(call which,EDITORCONFIG_CHECKER,editorconfig-checker)
ifeq (EDITORCONFIG_CHECKER_NOT_FOUND,$(EDITORCONFIG_CHECKER))
# NOTE the PyPI package ships the same binary, as `ec`. It can lag behind brew.
export EDITORCONFIG_CHECKER_VSN ?= >=3,<5
EDITORCONFIG_CHECKER = $(UVX) --from "editorconfig-checker$(EDITORCONFIG_CHECKER_VSN)" ec
else
$(call make-lazy,EDITORCONFIG_CHECKER)
endif

# NOTE add more patterns with |
EDITORCONFIG_CHECKER_EXCLUDE ?= ^$$

EDITORCONFIG_CHECKER_FLAGS += \
	-no-color \

EDITORCONFIG_CHECKER_FILES += \
	$(EDITORCONFIG_CHECKER_FILES_EXT) \

EDITORCONFIG_CHECKER_FILES_EXT = $(shell $(GIT_LS) | $(NOSYM))

EDITORCONFIG_CHECKER_FILES_FILTER_OUT += \
	$(DEFAULT_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: debug/editorconfig-checker
debug/editorconfig-checker:
	$(ECHO)
	$(ECHO_DO) "Debug EditorConfig Checker..."
	$(ECHO) "EDITORCONFIG_CHECKER=$(EDITORCONFIG_CHECKER)"
	$(ECHO) "EDITORCONFIG_CHECKER_EXCLUDE=$(EDITORCONFIG_CHECKER_EXCLUDE)"
	$(ECHO) "EDITORCONFIG_CHECKER_FILES=$(EDITORCONFIG_CHECKER_FILES)"
	$(ECHO) "EDITORCONFIG_CHECKER_FILES_EXT=$(EDITORCONFIG_CHECKER_FILES_EXT)"
	$(ECHO) "EDITORCONFIG_CHECKER_FILES_FILTER_OUT=$(EDITORCONFIG_CHECKER_FILES_FILTER_OUT)"
	$(ECHO) "EDITORCONFIG_CHECKER_FLAGS=$(EDITORCONFIG_CHECKER_FLAGS)"
	set -x && $(EDITORCONFIG_CHECKER) --version || true
	$(ECHO_DONE)


.PHONY: check/editorconfig-checker
check/editorconfig-checker:
	EDITORCONFIG_CHECKER_FILES_TMP=( \
		$(sort $(filter-out $(EDITORCONFIG_CHECKER_FILES_FILTER_OUT), $(EDITORCONFIG_CHECKER_FILES)))); \
	[[ "$${#EDITORCONFIG_CHECKER_FILES_TMP[@]}" = "0" ]] || { \
		$(EDITORCONFIG_CHECKER) -exclude "$(EDITORCONFIG_CHECKER_EXCLUDE)" $(EDITORCONFIG_CHECKER_FLAGS) \
			$${EDITORCONFIG_CHECKER_FILES_TMP[@]} 2>&1 \
				| { $(GREP) -v -e "^0 errors found" || true; }; \
	}


.PHONY: check/editorconfig-checker/%
check/editorconfig-checker/%:
	$(EDITORCONFIG_CHECKER) -exclude "$(EDITORCONFIG_CHECKER_EXCLUDE)" $(EDITORCONFIG_CHECKER_FLAGS) \
		$* 2>&1 \
		| { $(GREP) -v -e "^0 errors found" || true; }
