From Cases Require Import IsSingleLinkListEmpty_goal.

(* 义务 区分空序列与非空序列，证明非空时首地址不等于空指针，并在两条路径上归还原链表。 *)
Lemma body_IsSingleLinkListEmpty : IsSingleLinkListEmpty_correct.
Proof.
  unfold IsSingleLinkListEmpty_correct.
  start_function.
  unfold cell at 1.
  forward.
  destruct xs as [|q rest].
  - change (front nil) with nullval. forward.
  - unfold chain at 1. fold chain. Intros. unfold cell.
    change (front (q :: rest)) with q.
    forward. entailer!.
    + destruct q; try contradiction; reflexivity.
    + unfold chain at 2. fold chain. unfold cell. entailer!.
Qed.
