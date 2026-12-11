GITLAB_CI ?=
CI_SERVER_URL ?= https://gitlab.com
ifneq (,$(GITLAB_CI))
GITLAB_USERNAME = $(shell \
	$(GLAB) auth status 2>&1 | $(GREP) -o "Logged in to $(notdir $(GITLAB_HOST)) as [^ ]\+" | $(GREP) -o "[^ ]\+$$")
endif
# Only in CI: elsewhere glab keeps using its own default host.
ifneq (,$(GITLAB_CI))
export GITLAB_HOST ?= $(shell basename "$(CI_SERVER_URL)")
$(call make-lazy-once,GITLAB_HOST)
endif

# ------------------------------------------------------------------------------

# Opt-in: SANE_RELEASE += release/gitlab
.PHONY: release/gitlab
release/gitlab:
	$(GLAB) release create $(GIT_TAG) --notes "Release $(GIT_TAG)"
