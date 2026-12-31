From Cases Require Import InitSingleLinkList_goal.

(* 义务 写入 node_next 无需读取旧值。确认空指针和空堆分别满足空表的表头与链表谓词。 *)
Lemma body_InitSingleLinkList : InitSingleLinkList_correct.
Proof.
  unfold InitSingleLinkList_correct.
  start_function.
  forward.
  unfold cell, front, chain. entailer!.
Qed.
