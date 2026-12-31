From Cases Require Export sll.
From Cases Require Export SingleLinkListGetLen_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition node := Tstruct _SingleLinklistNode noattr.
Definition cell (p q : val) : mpred := data_at Tsh node q p.

Definition SingleLinkListGetLen_spec : ident * funspec :=
  DECLARE _SingleLinkListGetLen
  WITH p : val, xs : list val
  PRE [ tptr node ]
    PROP (Zlength xs <= Int.max_unsigned) PARAMS (p)
    SEP (cell p (front xs); chain cell xs)
  POST [ tuint ]
    PROP () RETURN (Vint (Int.repr (Zlength xs)))
    SEP (cell p (front xs); chain cell xs).

Definition Gprog : funspecs := ltac:(with_library prog [SingleLinkListGetLen_spec]).
Definition SingleLinkListGetLen_correct : Prop :=
  semax_body Vprog Gprog f_SingleLinkListGetLen SingleLinkListGetLen_spec.
