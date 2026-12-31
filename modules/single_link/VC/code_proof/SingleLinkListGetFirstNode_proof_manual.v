From Cases Require Import SingleLinkListGetFirstNode_goal.

(* 义务 哨兵字段必须可读。分别核对空表和非空表的返回地址，并保留原节点序列。 *)
Lemma body_SingleLinkListGetFirstNode : SingleLinkListGetFirstNode_correct.
Proof.
  unfold SingleLinkListGetFirstNode_correct.
  start_function.
  unfold cell at 1.
  forward.
  forward.
Qed.
