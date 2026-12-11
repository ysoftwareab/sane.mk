Makefile.lazy:
	@$(foreach V, $(sort $(.VARIABLES_LAZY)), \
		$(if $(filter $(V)_NOT_FOUND,$($V)),, \
			$(ECHO) "$V:=$(subst ",\",$($V))" >> $@;))
