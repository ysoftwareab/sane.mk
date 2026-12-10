ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif

# BEGIN # includes

include $(SANE_MK_ROOT)/template/sane.extra.mk

# heavy modules, on top of sane.extra.mk

include $(SANE_MK_ROOT)/extra/misc.docker.inc.mk
include $(SANE_MK_ROOT)/extra/misc.backlog.inc.mk
include $(SANE_MK_ROOT)/extra/misc.gcp.inc.mk
include $(SANE_MK_ROOT)/extra/misc.password.inc.mk
include $(SANE_MK_ROOT)/extra/misc.transcrypt.inc.mk

# END # includes

SANE_MK_INCLUDED := 1

endif
