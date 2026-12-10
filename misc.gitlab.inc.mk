GITLAB_CI ?=
CI_SERVER_URL ?= https://gitlab.com
ifneq (,$(GITLAB_CI))
GITLAB_USERNAME = $(shell \
	$(GLAB) auth status 2>&1 | $(GREP) -o "Logged in to $(notdir $(GITLAB_HOST)) as [^ ]\+" | $(GREP) -o "[^ ]\+$$")
endif
export GITLAB_HOST ?= $(shell basename "$(CI_SERVER_URL)")
