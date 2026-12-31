ROOT := $(abspath ../..)
export PATH := $(PATH):$(ROOT)/.tools/opam/vst217/bin
CASES := $(basename $(notdir $(wildcard annotated_C/src/*.c)))
ifneq ($(strip $(CASE)),)
CASES := $(filter $(CASE),$(CASES))
ifneq ($(words $(CASES)),1)
$(error Unknown or ambiguous CASE)
endif
endif

.PHONY: all clean $(CASES)
all: $(CASES)
$(CASES):
	@mkdir -p ".build/$@" && \
	$(MAKE) --no-print-directory -C ".build/$@" -f "$(ROOT)/scripts/proof.mk" \
	  NAME="$@" \
	  SOURCE="$(CURDIR)/VC/code_proof" SHARED="$(CURDIR)/lib" "$@_goal_check.vo"

BUILD_DIR := .build$(if $(strip $(CASE)),/$(CASES))
clean:
	@if test -d "$(BUILD_DIR)"; then rm -r -- "$(BUILD_DIR)"; fi
