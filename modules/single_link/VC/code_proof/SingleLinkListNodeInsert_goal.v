From Cases Require Export sll.
From Cases Require Export SingleLinkListNodeInsert_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition node := Tstruct _SingleLinklistNode noattr.
Definition cell (p q : val) : mpred := data_at Tsh node q p.

Definition SingleLinkListNodeInsert_spec : ident * funspec :=
  DECLARE _SingleLinkListNodeInsert
  WITH p : val, q : val, xs : list val
  PRE [ tptr node, tptr node ]
    PROP () PARAMS (p; q)
    SEP (cell p (front xs); data_at_ Tsh node q; chain cell xs)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (cell p (front (q :: xs)); chain cell (q :: xs)).

Definition Gprog : funspecs := ltac:(with_library prog [SingleLinkListNodeInsert_spec]).
Definition SingleLinkListNodeInsert_correct : Prop :=
  semax_body Vprog Gprog f_SingleLinkListNodeInsert SingleLinkListNodeInsert_spec.
