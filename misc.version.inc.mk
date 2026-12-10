# ------------------------------------------------------------------------------

# Opt-in, forge specific: SANE_VERSION_RELEASE += version/release/github (or .../gitlab).
# Each entry may have a version/preflight/... twin, run before the version is bumped.
SANE_VERSION_RELEASE ?= noop


# Git only: the branch, the tag and the moving branches (latest, vX, vX.Y) in one atomic push.
.PHONY: version/push
version/push:
	{ \
		$(GIT) push --atomic --no-follow-tags $(GIT_REMOTE_OR_ORIGIN) \
			HEAD:refs/heads/$(GIT_BRANCH) \
			refs/tags/$(GIT_TAG):refs/tags/$(GIT_TAG) \
			HEAD:refs/heads/latest \
			HEAD:refs/heads/$$($(ECHO) $(GIT_TAG) | $(CUT) -d. -f1-2) \
			HEAD:refs/heads/$$($(ECHO) $(GIT_TAG) | $(CUT) -d. -f1); \
	} || { \
		$(ECHO_ERR) "Failed to push. Reverting..."; \
		V= $(MAKE_DASH_F) version/revert; \
		exit 1; \
	}


# Safe to retry: `make version/release` for the tag at HEAD.
.PHONY: version/release
version/release:
	$(MAKE_DASH_F) $(SANE_VERSION_RELEASE)


.PHONY: version/preflight
version/preflight:
	$(MAKE_DASH_F) $(patsubst version/release/%,version/preflight/%,$(SANE_VERSION_RELEASE))


.PHONY: version/revert
version/revert:
	$(GIT) status
	[[ -z "$(GIT_TAG)" ]] || { \
		$(GIT) tag --delete $(GIT_TAG); \
		$(GIT) reset --hard HEAD~1; \
	}


.PHONY: version/patch version/minor version/major
version/patch version/minor version/major:
	$(eval VSN_LEVEL := $(@:version/%=%))
	$(MAKE_DASH_F)
	$(MAKE_DASH_F) version/preflight
	$(NPM) version $(VSN_LEVEL) || { \
		$(ECHO_ERR) "Failed to bump version. Reverting..."; \
		V= $(MAKE_DASH_F) version/revert; \
		exit 1; \
	}
	$(MAKE_DASH_F) version/push
	$(MAKE_DASH_F) version/release


.PHONY: version
version: version/patch
version: ## Publish bugfixes. Use 'make version/minor' for features, 'make version/major' for breaking changes.
	:
