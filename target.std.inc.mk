SANE_BUILD ?= noop
SANE_CHECK ?= noop
SANE_CLEAN ?= noop
SANE_DEBUG ?= noop
SANE_DEPS_FILES ?= noop
SANE_DEPS_FOLDERS ?= noop
SANE_DEPS_GITIGNORE ?= noop
SANE_DEPS_UPGRADE ?= noop
SANE_DIST ?= noop
SANE_SYSTEM ?= noop
SANE_TEST ?= noop

SANE_ALL_DEFAULT := deps check build
SANE_ALL ?= noop $(SANE_ALL_DEFAULT)

SANE_CI_DEFAULT := all test
SANE_CI ?= noop $(SANE_CI_DEFAULT)

SANE_DEPS_DEFAULT := deps/folders deps/files
ifeq ($(MAKE_PATH),$(GIT_ROOT))
SANE_DEPS_DEFAULT += deps/gitignore
endif
SANE_DEPS ?= noop $(SANE_DEPS_DEFAULT)

# NOTE SANE_<NAME>_FILTER_OUT drops targets from SANE_<NAME> when running it,
# e.g. SANE_CHECK_FILTER_OUT=check/yamllint make check
sane-filter-out = $(filter-out $(value $(1)_FILTER_OUT),$($(1)))

HELP_SANE_MEMBERS = $(filter-out noop \
	system all deps deps/files deps/folders deps/gitignore deps/upgrade \
	check build test dist ci clean debug, \
	$(SANE_SYSTEM) $(SANE_ALL) $(SANE_DEPS) $(SANE_DEPS_FILES) \
	$(SANE_DEPS_FOLDERS) $(SANE_DEPS_GITIGNORE) $(SANE_DEPS_UPGRADE) \
	$(SANE_CHECK) $(SANE_BUILD) $(SANE_TEST) $(SANE_DIST) $(SANE_CI) \
	$(SANE_CLEAN) $(SANE_DEBUG))

define help-sane-group
.PHONY: help/$(1)
help/$(1):
	$$(eval RANDOM_MARKER := $$(shell $$(HEXDUMP) -n 16 -e '4/4 "%08X" 1 "\n"' /dev/random))
	@$$(ECHO)
	@$$(ECHO) "$(1) targets:"
	@{ $$(foreach TARGET,$$(filter-out noop,$$($(2))),$$(ECHO) "  $$(TARGET)##";) \
		$$(HELP_TARGETS) | $$(GREP) -e "^  $(1)##" -e "^  $(1)/" || true; } | \
		$$(SED) "s|^  ||" | $$(SORT) -s -u -t'#' -k1,1 | $$(COLUMN) -t -s "##"
	@$$(ECHO)


endef
$(eval $(call help-sane-group,system,SANE_SYSTEM))
$(eval $(call help-sane-group,deps,SANE_DEPS))
$(eval $(call help-sane-group,check,SANE_CHECK))
$(eval $(call help-sane-group,build,SANE_BUILD))
$(eval $(call help-sane-group,test,SANE_TEST))
$(eval $(call help-sane-group,dist,SANE_DIST))
$(eval $(call help-sane-group,clean,SANE_CLEAN))

# NOTE use *.generated.* to mark generated files
GENERATED_FILES_FILTER_OUT = \
	$(wildcard *.generated.*) \
	$(wildcard */*.generated.*) \
	$(wildcard */*/*.generated.*) \
	$(wildcard */*/*/*.generated.*) \
	$(wildcard */*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*/*/*.generated.*) \
	$(wildcard */*/*/*/*/*/*/*/*/*/*.generated.*) \

# NOTE variable for filtering out files from checks
DEFAULT_FILES_FILTER_OUT += \
	LICENSE $(GIT_ROOT_REL)/LICENSE \
	NOTICE $(GIT_ROOT_REL)/NOTICE \
	UNLICENSE $(GIT_ROOT_REL)/UNLICENSE \
	$(GENERATED_FILES_FILTER_OUT) \

# ------------------------------------------------------------------------------

.PHONY: prehook/% posthook/%
prehook/%:
	:

posthook/%:
	:

# ------------------------------------------------------------------------------

.PHONY: system
system: prehook/system
system: ## Install system dependencies.
	$(RM) Makefile.lazy
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_SYSTEM)
	$(MAKE_DASH_F) check/gnu-compat
	$(MAKE_DASH_F) posthook/$@


.PHONY: all
all: prehook/all
all:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_ALL)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps
deps: prehook/deps
deps: ## Install local dependencies.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/files
deps/files: prehook/deps/files
deps/files:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_FILES)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/folders
deps/folders: prehook/deps/folders
deps/folders:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_FOLDERS)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/gitignore
deps/gitignore: prehook/deps/gitignore
deps/gitignore:
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_GITIGNORE)
	$(MAKE_DASH_F) posthook/$@


.PHONY: deps/upgrade
deps/upgrade: prehook/deps/upgrade
deps/upgrade: ## Upgrade local dependencies.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEPS_UPGRADE)
	$(MAKE_DASH_F) posthook/$@


.PHONY: check
check: prehook/check
check: ## Check.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_CHECK)
	$(MAKE_DASH_F) posthook/$@


.PHONY: build
build: prehook/build
build: ## Build.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_BUILD)
	$(MAKE_DASH_F) posthook/$@


.PHONY: test
test: prehook/test
test: ## Test.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_TEST)
	$(MAKE_DASH_F) posthook/$@


.PHONY: dist
dist: prehook/dist
dist: ## Build distribution files.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DIST)
	$(MAKE_DASH_F) posthook/$@

# ------------------------------------------------------------------------------

.PHONY: ci
ci: prehook/ci
ci: ## CI.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_CI)
	$(MAKE_DASH_F) posthook/$@


.PHONY: clean
clean: prehook/clean
clean: ## Clean.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_CLEAN)
	$(MAKE_DASH_F) posthook/$@


# NOTE SANE_DEBUG maps deps/*, check/* and test/* to debug/*; not every one has a debug target.
debug/%:
	:


.PHONY: debug
debug: prehook/debug
debug: ## Debug environment and software versions.
	$(MAKE_DASH_F) $(call sane-filter-out,SANE_DEBUG)
	$(MAKE_DASH_F) posthook/$@
