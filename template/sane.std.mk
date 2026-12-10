ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif

# BEGIN # includes

SANE_MK_TPL ?= std

include $(SANE_MK_ROOT)/sane.mk

include $(SANE_MK_ROOT)/exe.which.inc.mk # needed by the other exe.*.inc.mk files
include $(SANE_MK_ROOT)/exe.echo.inc.mk
include $(SANE_MK_ROOT)/exe.gnu.inc.mk
include $(SANE_MK_ROOT)/exe.misc.inc.mk

include $(SANE_MK_ROOT)/misc.chars.inc.mk
include $(SANE_MK_ROOT)/misc.git.inc.mk
include $(SANE_MK_ROOT)/misc.github.inc.mk
include $(SANE_MK_ROOT)/misc.gitlab.inc.mk
include $(SANE_MK_ROOT)/misc.os.inc.mk
include $(SANE_MK_ROOT)/misc.source-const.inc.mk
# only the top-most template loads misc.path here; extra loads it after its deps modules
ifeq (std,$(SANE_MK_TPL))
include $(SANE_MK_ROOT)/misc.path.inc.mk
endif

include $(SANE_MK_ROOT)/target.env.inc.mk
include $(SANE_MK_ROOT)/target.help.inc.mk
include $(SANE_MK_ROOT)/target.lazy.inc.mk
include $(SANE_MK_ROOT)/target.noop.inc.mk
include $(SANE_MK_ROOT)/target.printvar.inc.mk
include $(SANE_MK_ROOT)/target.shell.inc.mk
include $(SANE_MK_ROOT)/target.std.inc.mk
include $(SANE_MK_ROOT)/target.verbose.inc.mk

include $(SANE_MK_ROOT)/debug.env.inc.mk

SANE_DEBUG += \
	$(SANE_DEBUG_ENV) \

include $(SANE_MK_ROOT)/misc.release.inc.mk
include $(SANE_MK_ROOT)/misc.version.inc.mk

-include Makefile.lazy

# only the top-most template loads misc.lazy, after all other modules
ifeq (std,$(SANE_MK_TPL))
include $(SANE_MK_ROOT)/misc.lazy.inc.mk
endif

# END # includes

SANE_MK_INCLUDED := 1

endif
