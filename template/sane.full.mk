ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif

# BEGIN # includes

SANE_MK_TPL ?= full

include $(SANE_MK_ROOT)/template/sane.extra.mk

# heavy modules, on top of sane.extra.mk

include $(SANE_MK_ROOT)/extra/misc.docker.inc.mk
include $(SANE_MK_ROOT)/extra/misc.backlog.inc.mk
include $(SANE_MK_ROOT)/extra/misc.gcp.inc.mk
include $(SANE_MK_ROOT)/extra/misc.password.inc.mk
include $(SANE_MK_ROOT)/extra/misc.transcrypt.inc.mk
include $(SANE_MK_ROOT)/extra/misc.npm-version-publish.inc.mk
include $(SANE_MK_ROOT)/extra/check.ai-slop-detector.inc.mk

# NOTE ai-slop-detector runs in hard CI mode. Disabled; drop the noop/ prefix to enable
SANE_CHECK_MISC += \
	noop/check/ai-slop-detector \

# only the top-most template loads misc.lazy, after all other modules
ifeq (full,$(SANE_MK_TPL))
include $(SANE_MK_ROOT)/misc.lazy.inc.mk
endif

# END # includes

SANE_MK_INCLUDED := 1

endif
