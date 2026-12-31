Require Export VST.floyd.proofauto.
From Cases Require Export incr_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.

Definition incr_spec : ident * funspec :=
  DECLARE _incr
  WITH p : val, sh : share, x : Z
  PRE [ tptr tint ]
    PROP (writable_share sh; Int.min_signed <= x < Int.max_signed)
    PARAMS (p)
    SEP (data_at sh tint (Vint (Int.repr x)) p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (data_at sh tint (Vint (Int.repr (x + 1))) p).

Definition Gprog : funspecs := ltac:(with_library prog [incr_spec]).
Definition incr_correct : Prop := semax_body Vprog Gprog f_incr incr_spec.
