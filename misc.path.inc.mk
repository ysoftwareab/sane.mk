PATH_AQUA ?=
PATH_VENV ?=
PATH_COREPACK ?=
PATH_GO ?=
PATH_BREW ?=

PATH_ORDER = \
	$(PATH_COREPACK) \
	$(PATH_AQUA) \
	$(PATH_VENV) \
	$(PATH_GO) \
	$(PATH_BREW) \
	$(subst :, ,$(PATH)) \

# Keep the first occurrence of each word, in order
define path-dedupe
$(if $(1),$(firstword $(1)) $(call path-dedupe,$(filter-out $(firstword $(1)),$(1))))
endef

export PATH := $(subst $(space),:,$(strip $(call path-dedupe,$(PATH_ORDER))))
