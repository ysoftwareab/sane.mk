include template/sane.full.mk

## sane.mk
## 🍀 Run "make" and you're all set: it installs the dependencies, then checks and builds.

DEFAULT_FILES_FILTER_OUT += \
SANE_BUILD += \
	.devcontainer/devcontainer.json \
	$(wildcard bin/transcrypt@*/transcrypt) \
	$(wildcard bin/bashword@*/bashword) \
	gitconfig/dot.gitattributes_global \
	gitconfig/dot.gitignore_global \
	$(wildcard dist/*) \

SANE_BUILD += \
	.devcontainer/devcontainer.json \
	gitconfig/dot.gitattributes_global \
	gitconfig/dot.gitignore_global \

SANE_DIST += \
	dist/mk \

SANE_RELEASE += \
	release/github \

# ------------------------------------------------------------------------------

.PHONY: .devcontainer/devcontainer.json
.devcontainer/devcontainer.json: config/dot.vscode/extensions.json
.devcontainer/devcontainer.json: package.json
.devcontainer/devcontainer.json: .devcontainer/devcontainer.json.tpl
	$< > $@


.PHONY: gitconfig/dot.gitattributes_global
gitconfig/dot.gitattributes_global: gitconfig/dot.gitattributes_global.tpl
gitconfig/dot.gitattributes_global: gitconfig/dot.gitattributes_global.base
gitconfig/dot.gitattributes_global:
	$< > $@


.PHONY: gitconfig/dot.gitignore_global
gitconfig/dot.gitignore_global: gitconfig/dot.gitignore_global.tpl
gitconfig/dot.gitignore_global: gitconfig/dot.gitignore_global.base
gitconfig/dot.gitignore_global:
	$< > $@


.PHONY: dist/mk
dist/mk:
	$(MKDIR) dist
	$(CP) sane.mk dist/
	$(CP) template/sane.tf.mk dist/sane.tf.mk
	$(CP) template/sane.light.mk dist/sane.light.mk
	./template/sane.std.mk.tpl > dist/sane.std.mk
	./template/sane.extra.mk.tpl > dist/sane.extra.mk
	./template/sane.full.mk.tpl > dist/sane.full.mk
	for FILE in dist/sane.mk dist/sane.tf.mk dist/sane.std.mk dist/sane.extra.mk dist/sane.full.mk dist/sane.light.mk; do \
		{ $(SED) 's/^/# /; s/ *$$//' NOTICE; echo "# version: $(PKG_VSN)"; echo; cat "$${FILE}"; } > "$${FILE}.tmp"; \
		$(MV) "$${FILE}.tmp" "$${FILE}"; \
	done
