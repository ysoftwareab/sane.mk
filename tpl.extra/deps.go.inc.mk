# Go: `go.mod` is the source of truth (module graph, `go` and `toolchain` lines).
# Targets do nothing without a go.mod, like deps/uv without uv.lock.

GO_ENABLED = $(wildcard go.mod)
GO_PACKAGES ?= ./...

# NOTE same defaults as `go env GOBIN GOPATH`, computed without spawning a shell
GO_BIN ?= $(or $(GOBIN),$(firstword $(subst :, ,$(or $(GOPATH),$(HOME)/go)))/bin)

# Where `go install` puts tools (applied by misc.path.inc.mk)
PATH_GO ?=
ifneq (,$(GO_ENABLED))
PATH_GO += $(GO_BIN)
endif

# ------------------------------------------------------------------------------

.PHONY: debug/go
debug/go:
	$(ECHO)
	$(ECHO_DO) "Debug Go..."
	$(ECHO) "GO=$(GO)"
	$(ECHO) "GO_BIN=$(GO_BIN)"
	$(ECHO) "GO_PACKAGES=$(GO_PACKAGES)"
	set -x && $(GO) version || true
	set -x && $(GO) env GOTOOLCHAIN GOFLAGS GOPROXY GOPRIVATE GOMODCACHE GOCACHE || true
	$(ECHO_DONE)


.PHONY: deps/go
deps/go:
ifneq (,$(GO_ENABLED))
	$(GO) mod download
endif


.PHONY: deps/upgrade/go
deps/upgrade/go:
ifneq (,$(GO_ENABLED))
	$(GO) get -u $(GO_PACKAGES)
	$(GO) mod tidy
endif
