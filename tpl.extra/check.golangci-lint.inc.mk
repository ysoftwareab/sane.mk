GOLANGCI_LINT ?= $(call which,GOLANGCI_LINT,golangci-lint)
ifeq (GOLANGCI_LINT_NOT_FOUND,$(GOLANGCI_LINT))
export GOLANGCI_LINT_VSN ?= v2.15.0
GOLANGCI_LINT = $(GO) run github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VSN)
else
$(call make-lazy-once,GOLANGCI_LINT)
endif

GOLANGCI_LINT_FLAGS += \

# ------------------------------------------------------------------------------

.PHONY: debug/golangci-lint
debug/golangci-lint:
	$(ECHO)
	$(ECHO_DO) "Debug golangci-lint..."
	$(ECHO) "GOLANGCI_LINT=$(GOLANGCI_LINT)"
	$(ECHO) "GOLANGCI_LINT_FLAGS=$(GOLANGCI_LINT_FLAGS)"
	set -x && $(GOLANGCI_LINT) --version || true
	$(ECHO_DONE)


# Formatters (gofmt, goimports) run here too, when `formatters:` is set in .golangci.yml.
.PHONY: check/golangci-lint
check/golangci-lint:
ifneq (,$(wildcard go.mod))
	$(GOLANGCI_LINT) run $(GOLANGCI_LINT_FLAGS) $(GO_PACKAGES)
endif
