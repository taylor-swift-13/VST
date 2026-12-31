From Cases Require Import incr_goal incr_proof_auto.

(* 义务 读写 p 需要可写份额。由 x < INT_MAX 推出加一不会有符号溢出，写回后须归还原份额。 *)
Lemma body_incr : incr_correct.
Proof.
  unfold incr_correct.
  start_function.
  assert (Int.min_signed <= x + 1 <= Int.max_signed) by (apply incr_range; lia).
  forward.
  forward.
  entailer!.
Qed.
