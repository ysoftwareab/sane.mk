SANE_DEBUG_ENV += \
	debug/env/homebrew \
	debug/env/python \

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

.PHONY: debug/env/python
debug/env/python:
	$(ECHO)
	$(ECHO_DO) "Debug env (Python)..."
	$(ECHO) "PYTHON=$(PYTHON)"
	$(ECHO) "PYTHON3=$(PYTHON3)"
	set -x && $(PYTHON) --version || true
	set -x && $(PYTHON3) --version || true
	$(ECHO_DONE)
