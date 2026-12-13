GOLANGCI_LINT_VSN ?= v2.15.0
GOLANGCI_LINT ?= $(call which,GOLANGCI_LINT,golangci-lint,\
	$(GO) run github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VSN))
$(call make-lazy-once,GOLANGCI_LINT)

GOLANGCI_LINT_FLAGS += \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
ifneq (,$(GO_ENABLED))
ifeq (,$(wildcard .golangci.yml .golangci.yaml .golangci.toml .golangci.json))
SANE_DEPS_FILES += .golangci.yml
endif
endif
endif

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
ifneq (,$(GO_ENABLED))
	$(GOLANGCI_LINT) run $(GOLANGCI_LINT_FLAGS) $(GO_PACKAGES)
endif
