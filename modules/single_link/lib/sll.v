Require Export VST.floyd.proofauto.
Local Open Scope logic.

(* The sentinel is separate. xs lists the addresses of the data nodes. *)
Definition front (xs : list val) : val := hd nullval xs.

Fixpoint chain (cell : val -> val -> mpred) (xs : list val) : mpred :=
  match xs with
  | nil => emp
  | p :: rest => !! isptr p && (cell p (front rest) * chain cell rest)
  end.

Arguments chain cell xs : simpl never.

Lemma front_is_pointer_or_null : forall cell xs,
  chain cell xs |-- !! is_pointer_or_null (front xs).
Proof.
  intros cell [|p rest].
  - change (front nil) with nullval. entailer!.
  - change (front (p :: rest)) with p.
    unfold chain. fold chain. entailer!.
Qed.

#[export] Hint Resolve front_is_pointer_or_null : saturate_local.
