From Cases Require Import CircularAreaReset_goal.

(* 义务 核对三个清零字段的写权限、类型及偏移，并确认其余五个字段在每次更新后保持原值。 *)
Lemma body_CircularAreaReset : CircularAreaReset_correct.
Proof.
  unfold CircularAreaReset_correct.
  start_function.
  forward.
  forward.
  forward.
  entailer!.
Qed.
