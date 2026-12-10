# Checks that only need the `go` command. Linting is in check.golangci-lint,
# vulnerabilities in check.govulncheck.

# Paths whose generated output must be committed and up to date.
GO_GENERATE_PATHS ?= .

# ------------------------------------------------------------------------------

.PHONY: check/go/vet
check/go/vet:
ifneq (,$(wildcard go.mod))
	$(GO) vet $(GO_PACKAGES)
endif


.PHONY: check/go/tidy
check/go/tidy:
ifneq (,$(wildcard go.mod))
	$(GO) mod tidy -diff
endif


# Fails when `go generate` changes the tracked or untracked files under
# GO_GENERATE_PATHS. It compares before and after, so a dirty tree is fine.
.PHONY: check/go/generate
check/go/generate:
ifneq (,$(wildcard go.mod))
	$(GIT) grep -q "^//go:generate" -- "*.go" || exit 0; \
	STATE() { $(GIT) status --porcelain=v2 -- $(GO_GENERATE_PATHS); $(GIT) diff -- $(GO_GENERATE_PATHS); }; \
	BEFORE="$$(STATE)"; \
	$(GO) generate $(GO_PACKAGES); \
	AFTER="$$(STATE)"; \
	[[ "$${BEFORE}" = "$${AFTER}" ]] || { \
		$(ECHO_ERR) "go generate changed $(GO_GENERATE_PATHS). Commit the result."; \
		exit 1; \
	}
endif
