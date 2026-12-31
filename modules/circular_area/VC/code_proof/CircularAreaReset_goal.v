Require Export VST.floyd.proofauto.
From Cases Require Export CircularAreaReset_clight.

#[export] Instance CompSpecs : compspecs. make_compspecs prog. Defined.
Definition Vprog : varspecs. mk_varspecs prog. Defined.
Definition area := Tstruct _CircularArea noattr.

Definition CircularAreaReset_spec : ident * funspec :=
  DECLARE _CircularAreaReset
  WITH p : val, buf : val, r : val, w : val, head : val, tail : val,
       capacity : val, status : val, ops : val
  PRE [ tptr area ]
    PROP () PARAMS (p)
    SEP (data_at Tsh area (buf, (r, (w, (head, (tail, (capacity, (status, ops))))))) p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (data_at Tsh area (buf, (Vint Int.zero, (Vint Int.zero,
          (head, (tail, (capacity, (Vint Int.zero, ops))))))) p).

Definition Gprog : funspecs := ltac:(with_library prog [CircularAreaReset_spec]).
Definition CircularAreaReset_correct : Prop :=
  semax_body Vprog Gprog f_CircularAreaReset CircularAreaReset_spec.
