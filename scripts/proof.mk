# Compile saved sources or an isolated copy prepared by the verification skill.
ROCQ ?= rocq
SOURCE ?= .
SHARED ?= .
vpath %.v $(SOURCE) $(SHARED)
COMMON ?= $(notdir $(wildcard $(SHARED)/*.v))
LIB := $(notdir $(wildcard $(SOURCE)/$(NAME)_lib.v))
AUTO := $(notdir $(wildcard $(SOURCE)/$(NAME)_proof_auto.v))

.DELETE_ON_ERROR:
$(NAME)_proof_check.vo $(NAME)_goal_check.vo: $(NAME)_proof_manual.vo
$(NAME)_proof_manual.vo: $(NAME)_goal.vo $(AUTO:.v=.vo)
$(NAME)_proof_auto.vo: $(NAME)_goal.vo
$(NAME)_goal.vo: $(NAME)_clight.vo $(COMMON:.v=.vo) $(LIB:.v=.vo)
$(NAME)_lib.vo: $(NAME)_clight.vo $(COMMON:.v=.vo)

%.vo: %.v
	@echo "rocq compile $(@F)"
	@"$(ROCQ)" compile -q -Q . Cases -o "$@" "$<"
