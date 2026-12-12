ifndef SANE_MK_INCLUDED

ifndef SANE_MK_ROOT
SANE_MK_ROOT := $(shell dirname $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST)))))
endif

# BEGIN # includes

SANE_MK_TPL ?= extra

include $(SANE_MK_ROOT)/template/sane.std.mk

# BEGIN # extra


include $(SANE_MK_ROOT)/tpl.extra/debug.env.extra.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/misc.python.inc.mk

include $(SANE_MK_ROOT)/tpl.extra/target.brew.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/system.brewfile.inc.mk


include $(SANE_MK_ROOT)/tpl.extra/deps.aqua.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/deps.corepack.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/deps.git.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/deps.go.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/deps.mise.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/deps.uv.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/deps.venv.inc.mk

include $(SANE_MK_ROOT)/misc.path.inc.mk # after system and deps modules on purpose

include $(SANE_MK_ROOT)/tpl.extra/deps.vscode.inc.mk # gates on `code`, so after PATH is built

include $(SANE_MK_ROOT)/tpl.extra/build.go.inc.mk

include $(SANE_MK_ROOT)/tpl.extra/check.actionlint.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.editorconfig-checker.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.go.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.golangci-lint.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.govulncheck.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.markdownlint.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.ruff.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.shellcheck.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.shfmt.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.trufflehog.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.ty.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/check.yamllint.inc.mk

include $(SANE_MK_ROOT)/tpl.extra/test.bats.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/test.go.inc.mk
include $(SANE_MK_ROOT)/tpl.extra/test.pytest.inc.mk

include $(SANE_MK_ROOT)/tpl.extra/misc.scc.inc.mk

SANE_SYSTEM += \
	system/brewfile \

SANE_DEPS += \
	deps/aqua \
	deps/corepack \
	deps/mise \
	deps/uv \

SANE_DEPS_UPGRADE += \
	deps/upgrade/aqua \
	deps/upgrade/corepack \
	deps/upgrade/mise \
	deps/upgrade/uv \

SANE_DEPS += \
	deps/go \

SANE_DEPS_UPGRADE += \
	deps/upgrade/go \

SANE_CHECK_LINTERS_GO += \
	check/go/generate \
	check/go/tidy \
	check/go/vet \
	check/golangci-lint \

SANE_CHECK_INFOSEC += \
	check/govulncheck \

SANE_TEST += \
	test/go \

SANE_BUILD += \
	build/go \

SANE_CHECK_LINTERS_CORE += \
	check/editorconfig-checker \
	check/markdownlint \
	check/yamllint \

SANE_CHECK_LINTERS_PYTHON += \
	check/ruff \
	check/ty \

SANE_CHECK_LINTERS_SHELL += \
	check/shellcheck \
	check/shfmt \

SANE_CHECK_LINTERS += \
	$(SANE_CHECK_LINTERS_CORE) \
	$(SANE_CHECK_LINTERS_SHELL) \
	$(SANE_CHECK_LINTERS_PYTHON) \
	$(SANE_CHECK_LINTERS_GO) \

# opt-in by installing it: `make check/trufflehog` fails when run by hand without it
ifneq (TRUFFLEHOG_NOT_FOUND,$(TRUFFLEHOG))
SANE_CHECK_INFOSEC += \
	check/trufflehog \

endif

SANE_CHECK_MISC ?=

SANE_CHECK += \
	$(SANE_CHECK_LINTERS) \
	$(SANE_CHECK_INFOSEC) \
	$(SANE_CHECK_MISC) \

SANE_TEST += \
	test/bats \
	test/pytest \

SANE_DEBUG_OS ?=
SANE_DEBUG += \
	$(SANE_DEBUG_OS) \
	$(patsubst deps/%,debug/%,$(SANE_DEPS)) \
	$(patsubst check/%,debug/%,$(SANE_CHECK)) \
	$(patsubst test/%,debug/%,$(SANE_TEST)) \
	debug/scc \

ifeq ($(MAKE_PATH),$(GIT_ROOT))
SANE_DEPS += \
	deps/git \
	deps/vscode \

SANE_DEPS_FILES += \
	.editorconfig \
	.gitignore \
	.gitattributes \
	.mailmap \

ifneq (,$(wildcard go.mod))
ifeq (,$(wildcard .golangci.yml .golangci.yaml .golangci.toml .golangci.json))
SANE_DEPS_FILES += .golangci.yml
endif
endif

ifeq (,$(wildcard .markdownlint.json .markdownlint.jsonc .markdownlint.yaml .markdownlint.yml .markdownlintrc))
SANE_DEPS_FILES += .markdownlint.jsonc
endif

ifeq (,$(wildcard .ruff.toml ruff.toml))
SANE_DEPS_FILES += .ruff.toml
endif

ifeq (,$(wildcard .shellcheckrc shellcheckrc))
SANE_DEPS_FILES += .shellcheckrc
endif

ifeq (,$(wildcard .yamllint .yamllint.yaml .yamllint.yml))
SANE_DEPS_FILES += .yamllint
endif

SANE_DEPS_FOLDERS += \
	deps/folders/bin \
	deps/folders/config \
	deps/folders/dist \
	deps/folders/docs \
	deps/folders/test \
	deps/folders/tmp \

SANE_DEPS_GITIGNORE += \
	deps/gitignore/corepack \
	deps/gitignore/mise \
	deps/gitignore/uv \
	deps/gitignore/vscode \

SANE_CHECK_LINTERS_CORE += \
	check/actionlint \

endif

.aqua.yaml:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.editorconfig:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.gitattributes:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.gitignore:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.github/actionlint.yaml:
	$(TOUCH) $@


.mailmap:
	$(TOUCH) $@


.golangci.yml:
	$(CP) $(SANE_MK_ROOT_REL)/config/dot$@ $@


.markdownlint.jsonc:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.ruff.toml:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.shellcheckrc:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.yamllint:
	$(LN) -s $(SANE_MK_ROOT_REL)/config/dot$@ $@


.PHONY: deps/folders/bin
deps/folders/bin:
	$(MKDIR) bin/


.PHONY: deps/folders/config
deps/folders/config:
	$(MKDIR) config/


.PHONY: deps/folders/dist
deps/folders/dist:
	$(MKDIR) dist/


.PHONY: deps/folders/docs
deps/folders/docs:
	$(MKDIR) docs/


.PHONY: deps/folders/test
deps/folders/test:
	$(MKDIR) test/


.PHONY: deps/folders/tmp
deps/folders/tmp: .gitignore
	$(MKDIR) tmp/

# END # extra

# only the top-most template loads misc.lazy, after all other modules
ifeq (extra,$(SANE_MK_TPL))
include $(SANE_MK_ROOT)/misc.lazy.inc.mk
endif

# END # includes

SANE_MK_INCLUDED := 1

endif
