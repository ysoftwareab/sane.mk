GOVULNCHECK_VSN ?= v1.10.0
GOVULNCHECK ?= $(call which,GOVULNCHECK,govulncheck,$(GO) run golang.org/x/vuln/cmd/govulncheck@$(GOVULNCHECK_VSN))
$(call make-lazy-once,GOVULNCHECK)

GOVULNCHECK_FLAGS += \

# ------------------------------------------------------------------------------

.PHONY: debug/govulncheck
debug/govulncheck:
	$(ECHO)
	$(ECHO_DO) "Debug govulncheck..."
	$(ECHO) "GOVULNCHECK=$(GOVULNCHECK)"
	$(ECHO) "GOVULNCHECK_FLAGS=$(GOVULNCHECK_FLAGS)"
	set -x && $(GOVULNCHECK) -version || true
	$(ECHO_DONE)


# Known vulnerabilities in the code this module calls.
.PHONY: check/govulncheck
check/govulncheck:
ifneq (,$(wildcard go.mod))
	$(GOVULNCHECK) $(GOVULNCHECK_FLAGS) $(GO_PACKAGES)
endif
