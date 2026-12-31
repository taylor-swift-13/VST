From Cases Require Import SingleLinkListGetLen_goal.

(* 义务 入口计数为零，未访问后缀是整个 xs。每次条件判断都要求首地址是有效指针或空值。 *)
(* 义务 非空后缀提供读取下一指针的权限。计数加一后应等于已访问节点数，并保持可恢复原链表的资源。 *)
(* 义务 退出时后缀为空。返回值应等于原长，且能重新组合全部节点和哨兵。 *)
Lemma body_SingleLinkListGetLen : SingleLinkListGetLen_correct.
Proof.
  unfold SingleLinkListGetLen_correct.
  start_function.
  unfold cell at 1.
  forward.
  forward.
  forward_while
    (EX rest : list val,
      PROP ()
      LOCAL (temp _length (Vint (Int.repr (Zlength xs - Zlength rest)));
             temp _tmp_list (front rest))
      SEP (cell p (front xs); chain cell rest; chain cell rest -* chain cell xs)).
  - Exists xs. rewrite Z.sub_diag. unfold cell. entailer!. apply wand_sepcon_adjoint. cancel.
  - destruct rest as [|q tail].
    + change (front nil) with nullval. entailer!.
    + change (front (q :: tail)) with q.
      unfold chain at 1. fold chain. Intros. unfold cell. entailer!.
  - destruct rest as [|q tail].
    + change (front nil) with nullval in *. contradiction.
    + change (front (q :: tail)) with q in *.
      unfold chain at 1. fold chain. Intros. unfold cell at 2.
      forward.
      forward.
      Exists tail. rewrite Zlength_cons. entailer!.
      * do 2 f_equal. lia.
      * apply -> wand_sepcon_adjoint.
        rewrite sepcon_assoc, (sepcon_comm _ (chain cell tail)), <- sepcon_assoc.
        apply wand_frame_elim'. unfold chain at 2. fold chain. unfold cell. entailer!.
  - destruct rest as [|q tail].
    + rewrite Zlength_nil, Z.sub_0_r. forward. entailer!.
      rewrite <- (emp_sepcon (chain cell nil -* chain cell xs)%logic).
      change emp with (chain cell nil). apply wand_frame_elim.
    + change (front (q :: tail)) with q in *.
      unfold chain at 1. fold chain. Intros. subst q. contradiction.
Qed.
