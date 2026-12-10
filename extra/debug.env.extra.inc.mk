SANE_DEBUG_ENV += \
	debug/env/docker \
	debug/env/homebrew \

# ------------------------------------------------------------------------------


.PHONY: debug/env/docker
debug/env/docker:
	$(ECHO)
	$(ECHO_DO) "Debug env (Docker)..."
	$(ECHO) "DOCKER=$(DOCKER)"
	set -x && $(DOCKER) --version || true
	set -x && $(DOCKER) version || true
	set -x && $(DOCKER) info || true
	set -x && $(DOCKER) buildx version || true
	set -x && $(DOCKER) buildx ls || true
	set -x && $(DOCKER) buildx inspect --bootstrap || true
	set -x && $(DOCKER) compose version || true
	$(ECHO_DONE)


.PHONY: debug/env/homebrew
debug/env/homebrew:
	$(ECHO)
	$(ECHO_DO) "Debug env (Homebrew)..."
	$(ECHO) "BREW=$(BREW)"
	$(ECHO) "HOMEBREW_PREFIX=$(HOMEBREW_PREFIX)"
	set -x && $(BREW) --version || true
	set -x && $(BREW) doctor || true
	$(ECHO_DONE)
