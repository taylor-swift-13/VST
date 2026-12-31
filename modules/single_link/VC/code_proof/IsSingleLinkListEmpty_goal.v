From Cases Require Export sll.
From Cases Require Export IsSingleLinkListEmpty_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition node := Tstruct _SingleLinklistNode noattr.
Definition cell (p q : val) : mpred := data_at Tsh node q p.

Definition IsSingleLinkListEmpty_spec : ident * funspec :=
  DECLARE _IsSingleLinkListEmpty
  WITH p : val, xs : list val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (cell p (front xs); chain cell xs)
  POST [ tint ]
    PROP () RETURN (Vint (match xs with nil => Int.one | _ => Int.zero end))
    SEP (cell p (front xs); chain cell xs).

Definition Gprog : funspecs := ltac:(with_library prog [IsSingleLinkListEmpty_spec]).
Definition IsSingleLinkListEmpty_correct : Prop :=
  semax_body Vprog Gprog f_IsSingleLinkListEmpty IsSingleLinkListEmpty_spec.
