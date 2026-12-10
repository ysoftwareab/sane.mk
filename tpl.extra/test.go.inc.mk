# -race needs cgo. Do not set CGO_ENABLED=0 for tests, only for release builds.
GO_TEST_FLAGS += \
	-race \
	-shuffle=on \

# Fuzz targets, one per line: FuzzName=./pkg/path/
GO_FUZZ_TARGETS += \

GO_FUZZ_TIME ?= 10s

# ------------------------------------------------------------------------------

.PHONY: debug/go/test
debug/go/test:
	$(ECHO)
	$(ECHO_DO) "Debug go test..."
	$(ECHO) "GO_TEST_FLAGS=$(GO_TEST_FLAGS)"
	$(ECHO) "GO_FUZZ_TARGETS=$(GO_FUZZ_TARGETS)"
	$(ECHO) "GO_FUZZ_TIME=$(GO_FUZZ_TIME)"
	$(ECHO_DONE)


.PHONY: test/go
test/go:
ifneq (,$(wildcard go.mod))
	$(GO) test $(GO_TEST_FLAGS) $(GO_PACKAGES)
endif


# Not in the default `test`: fuzzing is time-boxed, not a pass/fail unit test.
.PHONY: test/go/fuzz
test/go/fuzz:
ifneq (,$(wildcard go.mod))
	for TARGET in $(GO_FUZZ_TARGETS); do \
		$(GO) test -run='^$$' -fuzz="^$${TARGET%%=*}$$" -fuzztime=$(GO_FUZZ_TIME) "$${TARGET#*=}"; \
	done
endif
