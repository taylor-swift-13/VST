Require Export VST.floyd.proofauto.
From Cases Require Export InitDoubleLinkList_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition node := Tstruct _SysDoubleLinklistNode noattr.

Definition InitDoubleLinkList_spec : ident * funspec :=
  DECLARE _InitDoubleLinkList
  WITH p : val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (data_at_ Tsh node p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (data_at Tsh node (p, p) p).

Definition Gprog : funspecs := ltac:(with_library prog [InitDoubleLinkList_spec]).
Definition InitDoubleLinkList_correct : Prop :=
  semax_body Vprog Gprog f_InitDoubleLinkList InitDoubleLinkList_spec.
