# Releases on a forge. Independent of misc.version: it works on the tag at HEAD, however it got there.
# Opt-in: SANE_RELEASE += release/github (or release/gitlab)
SANE_RELEASE ?= noop


# ------------------------------------------------------------------------------

.PHONY: release
release: ## Create a forge release for the tag at HEAD. Opt-in with SANE_RELEASE.
	$(MAKE_DASH_F) $(SANE_RELEASE)
