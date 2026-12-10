ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif

# BEGIN # includes

include $(SANE_MK_ROOT)/template/sane.extra.mk

# heavy modules, on top of sane.extra.mk

include $(SANE_MK_ROOT)/extra/misc.docker.inc.mk
include $(SANE_MK_ROOT)/extra/misc.gcp.inc.mk
include $(SANE_MK_ROOT)/extra/misc.gocan.inc.mk
include $(SANE_MK_ROOT)/extra/misc.transcrypt.inc.mk

include $(SANE_MK_ROOT)/extra/system.brewfile.inc.mk

include $(SANE_MK_ROOT)/extra/debug.env.inc.mk

include $(SANE_MK_ROOT)/extra/deps.corepack.inc.mk

SANE_SYSTEM += \
	system/brewfile \

SANE_DEPS += \
	deps/corepack \

SANE_DEPS_UPGRADE += \
	deps/upgrade/corepack \

SANE_DEBUG += \
	debug/gocan \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
SANE_DEPS_GITIGNORE += \
	deps/gitignore/corepack \

endif

# re-run after the heavy modules, so PATH gets their directories too
include $(SANE_MK_ROOT)/misc.path.inc.mk

# END # includes

SANE_MK_INCLUDED := 1

endif
