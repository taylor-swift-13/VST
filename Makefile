MODULES := $(patsubst %/Makefile,%,$(wildcard modules/*/Makefile examples/*/Makefile))

# A bare name must identify just one module.
ifneq ($(strip $(CASE)),)
ifneq ($(dir $(CASE)),./)
MODULES := $(filter %/$(patsubst %/,%,$(dir $(CASE))),$(MODULES))
endif
MODULES := $(strip $(foreach m,$(MODULES),$(if $(wildcard $(m)/annotated_C/src/$(notdir $(CASE)).c),$(m))))
ifneq ($(words $(MODULES)),1)
$(error Specify a unique CASE=function or CASE=module/function)
endif
endif

.PHONY: all clean $(MODULES)
all clean: $(MODULES)
$(MODULES):
	@$(MAKE) --no-print-directory -C "$@" CASE="$(notdir $(CASE))" $(filter all clean,$(MAKECMDGOALS))
