From Cases Require Export sll.
From Cases Require Export SingleLinkListGetFirstNode_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition node := Tstruct _SingleLinklistNode noattr.
Definition cell (p q : val) : mpred := data_at Tsh node q p.

Definition SingleLinkListGetFirstNode_spec : ident * funspec :=
  DECLARE _SingleLinkListGetFirstNode
  WITH p : val, xs : list val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (cell p (front xs); chain cell xs)
  POST [ tptr node ]
    PROP () RETURN (front xs)
    SEP (cell p (front xs); chain cell xs).

Definition Gprog : funspecs := ltac:(with_library prog [SingleLinkListGetFirstNode_spec]).
Definition SingleLinkListGetFirstNode_correct : Prop :=
  semax_body Vprog Gprog f_SingleLinkListGetFirstNode SingleLinkListGetFirstNode_spec.
