From Cases Require Import incr_goal.

Lemma incr_range (x : Z) :
  Int.min_signed <= x < Int.max_signed ->
  Int.min_signed <= x + 1 <= Int.max_signed.
Proof. lia. Qed.
