export NBSTRIPOUT_VSN ?= >=0.9.0,<0.10

# Recursive, so a SANE_MK_ROOT set after this file still applies.
GIT_ATTRIBUTES_GLOBAL_FILE ?= $(SANE_MK_ROOT)/gitconfig/dot.gitattributes_global
GIT_IGNORE_GLOBAL_FILE ?= $(SANE_MK_ROOT)/gitconfig/dot.gitignore_global

# ------------------------------------------------------------------------------

$(GIT_COMMON_DIR)/info/attributes:
	$(MKDIR) $(dir $@)
	$(LN) -s $(GIT_ATTRIBUTES_GLOBAL_FILE) $@


$(GIT_COMMON_DIR)/info/exclude:
	$(MKDIR) $(dir $@)
	$(LN) -s $(GIT_IGNORE_GLOBAL_FILE) $@


.PHONY: deps/git
deps/git: $(GIT_COMMON_DIR)/info/attributes
deps/git: $(GIT_COMMON_DIR)/info/exclude
deps/git:
	:
# FIXME needs more work
# 	$(GIT) config filter.nbstripout.clean "uvx 'nbstripout$(NBSTRIPOUT_VSN)'"
# 	$(GIT) config filter.nbstripout.smudge "cat"
# 	$(GIT) config filter.nbstripout.required "true"
# 	$(GIT) config diff.ipynb.textconv "uvx 'nbstripout$(NBSTRIPOUT_VSN)' -t"
