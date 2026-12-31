From Cases Require Import InitDoubleLinkList_goal.

(* 义务 两个字段均需可写。第二次写入必须保持第一个字段指向同一表头。 *)
Lemma body_InitDoubleLinkList : InitDoubleLinkList_correct.
Proof.
  unfold InitDoubleLinkList_correct.
  start_function.
  forward.
  forward.
  entailer!.
Qed.
