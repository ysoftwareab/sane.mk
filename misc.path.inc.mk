PATH_AQUA ?=
PATH_BREW ?=
PATH_COREPACK ?=
PATH_GO ?=
PATH_MISE ?=
PATH_VENV ?=

# Priority, highest first: earlier entries win (path-dedupe keeps the first).
# Project-pinned tools, then the project venv, then user-global toolchains,
# then the inherited $PATH last.
PATH_ORDER = \
	$(PATH_COREPACK) \
	$(PATH_AQUA) \
	$(PATH_MISE) \
	$(PATH_VENV) \
	$(PATH_GO) \
	$(PATH_BREW) \
	$(subst :, ,$(PATH)) \

# Keep the first occurrence of each word, in order
define path-dedupe
$(if $(1),$(firstword $(1)) $(call path-dedupe,$(filter-out $(firstword $(1)),$(1))))
endef

export PATH := $(subst $(space),:,$(strip $(call path-dedupe,$(PATH_ORDER))))
