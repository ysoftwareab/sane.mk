PYTHON_FILES_EXT = $(shell printf '%s\n' $(GIT_LS_ONCE) | $(GREP) -e "\.py$$")
PYTHON_FILES_SHEBANG = \
	$(shell printf '%s\n' $(GIT_LS_ONCE) | \
		while read -r FILE; do \
		[[ ! -L "$${FILE}" ]] || continue; \
		[[ -f "$${FILE}" ]] || continue; \
		[[ -x "$${FILE}" ]] || continue; \
		$(HEAD) -n1 "$${FILE}" | $(GREP) "^$(hash)!/" | $(GREP) -q -e "\b\(python\|python2\|python3\|uv\)\b" || continue; \
		$(ECHO) "$${FILE}"; \
	done)
$(foreach VAR,PYTHON_FILES_EXT PYTHON_FILES_SHEBANG,$(call make-lazy-once,$(VAR)))
