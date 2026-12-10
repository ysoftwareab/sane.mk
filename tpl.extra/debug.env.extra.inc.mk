SANE_DEBUG_ENV += \
	debug/env/homebrew \

# ------------------------------------------------------------------------------


.PHONY: debug/env/homebrew
debug/env/homebrew:
	$(ECHO)
	$(ECHO_DO) "Debug env (Homebrew)..."
	$(ECHO) "BREW=$(BREW)"
	$(ECHO) "HOMEBREW_PREFIX=$(HOMEBREW_PREFIX)"
	set -x && $(BREW) --version || true
	set -x && $(BREW) doctor || true
	$(ECHO_DONE)
