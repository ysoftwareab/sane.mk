PATH_AQUA ?=
PATH_BREW ?=
PATH_COREPACK ?=
PATH_GO ?=
PATH_MISE ?=
PATH_VENV ?=

# Highest priority first
PATH_LOCAL = \
	$(PATH_COREPACK) \
	$(PATH_VENV) \
	$(PATH_GO) \

# Keep the first occurrence of each word, in order
define path-dedupe
$(if $(1),$(firstword $(1)) $(call path-dedupe,$(filter-out $(firstword $(1)),$(1))))
endef

# Move the words of $(1) to the front of PATH
path-prepend = $(subst $(space),:,$(strip $(call path-dedupe,$(1)) $(filter-out $(1),$(subst :, ,$(PATH)))))

# Built in steps, lowest priority first, exporting after each one: a step can
# run what the earlier ones provide (brew may install aqua, aqua may install
# mise, mise may install the language tools).
export PATH := $(subst $(space),:,$(strip $(call path-dedupe,$(subst :, ,$(PATH)))))
export PATH := $(call path-prepend,$(PATH_BREW))
export PATH := $(call path-prepend,$(PATH_AQUA))
export PATH := $(call path-prepend,$(PATH_MISE))
export PATH := $(call path-prepend,$(PATH_LOCAL))

# Untrusted mise config: tool paths come out empty, so warn once.
MISE_TRUST_CHECKED ?=
ifdef MISE
ifneq (MISE_NOT_FOUND,$(MISE))
ifneq (,$(MISE_ENABLED))
ifeq (,$(MISE_TRUST_CHECKED))
export MISE_TRUST_CHECKED := 1 # make parses this file again in sub-makes
ifeq (,$(shell $(MISE) trust --show 2>/dev/null | grep ': trusted$$'))
$(warning mise config is not trusted: run `mise trust` once in this clone)
endif
endif
endif
endif
endif
