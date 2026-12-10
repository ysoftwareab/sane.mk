GITHUB_ACTIONS ?=
GITHUB_EVENT_NAME ?=
GITHUB_SERVER_URL ?= https://github.com
ifneq (,$(GITHUB_ACTIONS))
GITHUB_USERNAME = $(shell \
	$(GH) auth status 2>&1 | $(GREP) -o "Logged in to $(GH_HOST) \(as\|account\) [^ ]\+" | $(GREP) -o "[^ ]\+$$")
endif
export GH_HOST ?= $(shell basename "$(GITHUB_SERVER_URL)")


# Opt-in: SANE_VERSION_RELEASE += version/release/github
.PHONY: version/preflight/github
version/preflight/github:
	PERM="$$($(GH) repo view --json viewerPermission --jq .viewerPermission)"; \
	[[ "$${PERM}" =~ ^(WRITE|MAINTAIN|ADMIN)$$ ]] || { \
		$(ECHO_ERR) "gh has $${PERM:-no} permission on this repo, need WRITE. See 'gh auth status'." >&2; \
		exit 1; \
	}


.PHONY: version/release/github
version/release/github:
	$(GH) release create --verify-tag --generate-notes $(GIT_TAG)
