From Cases Require Export sll.
From Cases Require Export InitSingleLinkList_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition node := Tstruct _SingleLinklistNode noattr.
Definition cell (p q : val) : mpred := data_at Tsh node q p.

Definition InitSingleLinkList_spec : ident * funspec :=
  DECLARE _InitSingleLinkList
  WITH p : val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (data_at_ Tsh node p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (cell p (front nil); chain cell nil).

Definition Gprog : funspecs := ltac:(with_library prog [InitSingleLinkList_spec]).
Definition InitSingleLinkList_correct : Prop :=
  semax_body Vprog Gprog f_InitSingleLinkList InitSingleLinkList_spec.
