# editorconfig-checker-disable max-line-length

# Target groups, e.g. docker for docker/*: `make help` shows only help/docker,
# `make help/docker` shows the docker targets. A module declares its group with
#   HELP_GROUPS += docker
#   help/docker: HELP_GROUP = docker
#   help/docker: help/group
#   help/docker: ## Show the docker targets.
HELP_GROUPS ?=

# Hidden targets, e.g. version in HELP_HIDE += version: `make help` skips them,
# `make help/all` still lists them. Works for targets without a group.
HELP_HIDE ?=

# Lines like "  target##text" for every `target: ## text`. Needs RANDOM_MARKER.
HELP_TARGETS = \
	$(CAT) $(MAKEFILE_LIST) | \
		$(SED) "s|^\([^$(hash).\$$\t][^=]\{1,\}\):[^=]\{0,\}[[:space:]]$(hash)$(hash)[[:space:]]\{1,\}\(.\{1,\}\)\$$|$(RANDOM_MARKER)  \1$(hash)$(hash)\2|g" | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(SORT) -u

.PHONY: help
help: help/main
help: ## Show this help message.
	:


.PHONY: help/main
help/main:
	$(eval RANDOM_MARKER := $(shell $(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$(ECHO)
	@$(ECHO) "usage: $(MAKE:$(firstword $(MAKE))=$$(basename $(firstword $(MAKE)))) [targets]"
#	print any manual instructions
	@$(ECHO)
	@$(CAT) $(MAKEFILE_LIST) | \
		$(SED) -e "s|^##[[:space:]]\{1,\}\(.\{1,\}\)\$$|$(RANDOM_MARKER)  \1|g" -e "s|^##\$$|$(RANDOM_MARKER)|g" | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(COLUMN) -t -s "##"
#	print main targets
	@$(ECHO)
	@$(ECHO) "Main targets:"
	@$(HELP_TARGETS) | \
		$(GREP) -v -e "^$$" $(foreach GROUP,$(HELP_GROUPS),-e "^  $(GROUP)/") $(foreach TARGET,$(HELP_HIDE) $(HELP_SANE_MEMBERS),-e "^  $(TARGET)##") | \
		$(COLUMN) -t -s "##"
	@$(ECHO)


.PHONY: help/group
help/group:
	$(eval RANDOM_MARKER := $(shell $(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$(ECHO)
	@$(ECHO) "$(HELP_GROUP) targets:"
	@$(HELP_TARGETS) | \
		{ $(GREP) -e "^  $(HELP_GROUP)/" -e "^  $(HELP_GROUP)##" || true; } | \
		$(COLUMN) -t -s "##"
	@$(ECHO)


.PHONY: help/all
help/all: ## Show this help message, including all targets and source Makefiles.
	$(eval RANDOM_MARKER := $(shell $(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$(ECHO)
	@$(ECHO) "usage: $(MAKE:$(firstword $(MAKE))=$$(basename $(firstword $(MAKE)))) [targets]"
#	print any manual instructions
	@$(ECHO)
	@$(CAT) $(MAKEFILE_LIST) | \
		$(SED) -e "s|^##[[:space:]]\{1,\}\(.\{1,\}\)\$$|$(RANDOM_MARKER)  \1|g" -e "s|^##\$$|$(RANDOM_MARKER)|g" | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(COLUMN) -t -s "##"
#	print all targets
	@$(ECHO)
	@$(ECHO) "Available targets:"
	@for Makefile in $(filter-out %Makefile.lazy,$(MAKEFILE_LIST)); do \
		$(CAT) $${Makefile} | \
		$(SED) "s|^\([^#.\$$\t][^=]\{1,\}\):[^#]\{0,\}\$$|$(RANDOM_MARKER)  \1##$${Makefile#$(MAKE_PATH)/}##|g" | \
		$(SED) "s|^\([^#.\$$\t][^=]\{1,\}\):[^#]\{0,\}\([[:space:]]##[[:space:]]\{1,\}\(.\{1,\}\)\)\?\$$|$(RANDOM_MARKER)  \1##$${Makefile#$(MAKE_PATH)/}##\3|g"; \
	done | \
		{ $(GREP) "^$(RANDOM_MARKER)" || true; } | \
		$(SED) "s|^$(RANDOM_MARKER)||g" | \
		$(SORT) -u | \
		$(COLUMN) -t -s "##"
	@$(ECHO)

.PHONY: help/vars
help/vars: ## Show the variables defined in the Makefiles. Use printvars for values.
	@for Makefile in $(filter-out %Makefile.lazy,$(MAKEFILE_LIST)); do \
		$(CAT) $${Makefile} | \
		$(SED) -n "s|^\([A-Za-z_][A-Za-z0-9_]*\)[[:space:]]*[?:+]*=.*\$$|\1##$${Makefile#$(MAKE_PATH)/}|p"; \
	done | \
		$(SORT) -u | \
		$(COLUMN) -t -s "##"

# editorconfig-checker-enable max-line-length
