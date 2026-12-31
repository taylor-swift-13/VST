From Cases Require Import SingleLinkListNodeInsert_goal.

(* 义务 新节点与哨兵、旧链表必须分离。两次写入后，核对新表头和原链表后缀的连接。 *)
Lemma body_SingleLinkListNodeInsert : SingleLinkListNodeInsert_correct.
Proof.
  unfold SingleLinkListNodeInsert_correct.
  start_function.
  unfold cell at 1.
  forward.
  forward.
  forward.
  change (front (q :: xs)) with q.
  unfold chain at 2. fold chain. unfold cell. entailer!.
Qed.
