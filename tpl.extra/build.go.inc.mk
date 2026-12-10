# Builds every main package under ./cmd (or the root package) into bin/.
GO_BUILD_PACKAGES ?= $(if $(wildcard cmd),./cmd/...,.)
GO_BUILD_OUT ?= bin/

GO_BUILD_FLAGS += \
	-trimpath \

# Static binaries by default. Tests keep cgo on: -race needs it.
GO_BUILD_CGO ?= 0

# ------------------------------------------------------------------------------

.PHONY: debug/go/build
debug/go/build:
	$(ECHO)
	$(ECHO_DO) "Debug go build..."
	$(ECHO) "GO_BUILD_CGO=$(GO_BUILD_CGO)"
	$(ECHO) "GO_BUILD_FLAGS=$(GO_BUILD_FLAGS)"
	$(ECHO) "GO_BUILD_OUT=$(GO_BUILD_OUT)"
	$(ECHO) "GO_BUILD_PACKAGES=$(GO_BUILD_PACKAGES)"
	$(ECHO_DONE)


.PHONY: build/go
build/go:
ifneq (,$(wildcard go.mod))
	$(MKDIR) $(GO_BUILD_OUT)
	CGO_ENABLED=$(GO_BUILD_CGO) $(GO) build $(GO_BUILD_FLAGS) -o $(GO_BUILD_OUT) $(GO_BUILD_PACKAGES)
endif
