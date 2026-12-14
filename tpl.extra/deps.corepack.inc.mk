export NPM_CONFIG_UPDATE_NOTIFIER = false

COREPACK_ENABLED = $(wildcard package.json)

PATH_COREPACK ?=
ifneq (,$(wildcard $(MAKE_PATH)/node_modules/.bin))
PATH_COREPACK += $(MAKE_PATH)/node_modules/.bin
endif

DEFAULT_FILES_FILTER_OUT += \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | $(GREP) -e "package-lock\.json$$") \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | $(GREP) -e "pnpm-lock\.yaml$$") \

# ------------------------------------------------------------------------------

.PHONY: debug/corepack
debug/corepack:
	$(ECHO)
	$(ECHO_DO) "Debug Corepack..."
	$(ECHO) "COREPACK=$(COREPACK)"
	set -x && $(COREPACK) --version || true
	set -x && which -a node && node --version || true
	$(ECHO_DONE)


.PHONY: deps/gitignore/corepack
deps/gitignore/corepack:
	:


.PHONY: deps/corepack/npm
deps/corepack/npm:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "npm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) npm ci


.PHONY: deps/corepack/npm-init
deps/corepack/npm-init:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "npm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) npm install


.PHONY: deps/corepack/pnpm
deps/corepack/pnpm:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "pnpm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) pnpm i --frozen-lockfile


.PHONY: deps/corepack/pnpm-init
deps/corepack/pnpm-init:
ifeq (,$(PKG_PACKAGE_MANAGER))
	$(ECHO) "$$($(JQ) '. += {"packageManager": "pnpm@11"}' package.json)" > package.json
	$(COREPACK) use pnpm@latest-11
endif
	$(COREPACK) pnpm i


.PHONY: deps/corepack
deps/corepack:
ifneq (,$(COREPACK_ENABLED))
	if [[ -e package-lock.json ]]; then \
		$(MAKE_DASH_F) deps/corepack/npm; \
	elif [[ "$(PKG_PACKAGE_MANAGER)" = npm* ]]; then \
		$(MAKE_DASH_F) deps/corepack/npm-init; \
	elif [[ -e pnpm-lock.yaml ]]; then \
		$(MAKE_DASH_F) deps/corepack/pnpm; \
	else \
		$(MAKE_DASH_F) deps/corepack/pnpm-init; \
	fi
else
	:
endif


.PHONY: deps/upgrade/corepack
deps/upgrade/corepack:
ifneq (,$(COREPACK_ENABLED))
	$(COREPACK) up
	if [[ -e package-lock.json ]]; then \
		$(COREPACK) npm update; \
	else \
		$(COREPACK) pnpm upgrade; \
	fi
else
	:
endif
