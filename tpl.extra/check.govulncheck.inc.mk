GOVULNCHECK ?= $(call which,GOVULNCHECK,govulncheck)
ifeq (GOVULNCHECK_NOT_FOUND,$(GOVULNCHECK))
export GOVULNCHECK_VSN ?= v1.10.0
GOVULNCHECK = $(GO) run golang.org/x/vuln/cmd/govulncheck@$(GOVULNCHECK_VSN)
else
$(call make-lazy-once,GOVULNCHECK)
endif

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
