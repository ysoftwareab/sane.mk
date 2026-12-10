unexport VIRTUAL_ENV # ignore vscode

# Project venv first, so it wins over the git root venv (applied by misc.path.inc.mk)
PATH_VENV ?=
ifneq (,$(wildcard $(MAKE_PATH)/.venv))
export VIRTUAL_ENV := $(MAKE_PATH)/.venv
PATH_VENV += $(VIRTUAL_ENV)/bin
endif
ifneq (,$(wildcard $(GIT_ROOT)/.venv))
PATH_VENV += $(GIT_ROOT)/.venv/bin
endif
