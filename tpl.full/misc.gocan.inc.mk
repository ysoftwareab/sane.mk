# gocan - analyze your code as a crime scene!
# https://github.com/fouadh/gocan
# install: brew tap fouadh/tap && brew install fouadh/tap/gocan

GOCAN ?= $(call which,GOCAN,gocan)
$(call make-lazy,GOCAN)

GOCAN_SCENE ?=
GOCAN_APP ?=

GOCAN_AFTER ?=
GOCAN_BEFORE ?=
GOCAN_DIRECTORY ?= .

GOCAN_DIR ?= $(GIT_ROOT)/.gocan

GOCAN_IMPORT_FLAGS += \
	$(if $(GOCAN_AFTER),--after $(GOCAN_AFTER)) \
	$(if $(GOCAN_BEFORE),--before $(GOCAN_BEFORE)) \
	--directory $(GOCAN_DIRECTORY)

GOCAN_ANALYSIS_FLAGS += \
	$(if $(GOCAN_AFTER),--after $(GOCAN_AFTER)) \
	$(if $(GOCAN_BEFORE),--before $(GOCAN_BEFORE)) \
	--csv

GOCAN_ANALYSIS := \
	code-age \
	code-churn \
	coupling \
	devs \
	entity-efforts \
	entity-efforts-per-author \
	main-developers \
	modus-operandi \
	revisions \
	revisions-authors \
	sum-of-coupling

# ------------------------------------------------------------------------------

.PHONY: debug/gocan
debug/gocan:
	$(ECHO)
	$(ECHO_DO) "Debug GOCAN..."
	$(ECHO) "GOCAN=$(GOCAN)"
	$(ECHO) "GOCAN_SCENE=$(GOCAN_SCENE)"
	$(ECHO) "GOCAN_APP=$(GOCAN_APP)"
	$(ECHO) "GOCAN_AFTER=$(GOCAN_AFTER)"
	$(ECHO) "GOCAN_BEFORE=$(GOCAN_BEFORE)"
	$(ECHO) "GOCAN_DIRECTORY=$(GOCAN_DIRECTORY)"
	$(ECHO) "GOCAN_IMPORT_FLAGS=$(GOCAN_IMPORT_FLAGS)"
	$(ECHO) "GOCAN_ANALYSIS=$(GOCAN_ANALYSIS)"
	$(ECHO) "GOCAN_DIR=$(GOCAN_DIR)"
	set -x && $(GOCAN) --help | $(HEAD) -n2 || true
	$(ECHO_DONE)


HELP_GROUPS += gocan

.PHONY: help/gocan
help/gocan: HELP_GROUP = gocan
help/gocan: help/group
help/gocan: ## Show the gocan targets.
	:


.PHONY: gocan/db/start
gocan/db/start: ## Start the embedded gocan database.
	$(GOCAN) start-db


.PHONY: gocan/db/stop
gocan/db/stop: ## Stop the embedded gocan database.
	$(GOCAN) stop-db


.PHONY: gocan/scene
gocan/scene: ## Create the gocan scene.
	$(GOCAN) create-scene $(GOCAN_SCENE)


.PHONY: gocan/app
gocan/app: ## Create the gocan app inside the scene.
	$(GOCAN) create-app $(GOCAN_APP) -s $(GOCAN_SCENE)


.PHONY: gocan/import
gocan/import: ## Import the app git history into the database.
	$(GOCAN) import-history $(GOCAN_APP) \
		-s $(GOCAN_SCENE) \
		$(GOCAN_IMPORT_FLAGS)


.PHONY: gocan/ui
gocan/ui: ## Serve the gocan UI in the browser.
	$(GOCAN) ui


.PHONY: gocan
gocan: $(GOCAN_ANALYSIS:%=gocan/%)
gocan: ## Run all gocan analyses (needs a running database).


.PHONY: gocan/%
gocan/%: ## Run one gocan analysis, e.g. gocan/revisions.
	$(MKDIR) $(GOCAN_DIR)
	$(GOCAN) $(patsubst gocan/%,%,$@) \
		$(GOCAN_APP) \
		-s $(GOCAN_SCENE) \
		$(GOCAN_ANALYSIS_FLAGS) \
		> $(GOCAN_DIR)/gocan.$*.csv
