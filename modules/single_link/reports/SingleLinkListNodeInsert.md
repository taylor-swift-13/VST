# SingleLinkListNodeInsert · PASS

[模块报告](REPORT.md) · [完整构建日志](SingleLinkListNodeInsert.log) · 2026-12-31T16:56:30+08:00 · 10.73 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　调用者独占哨兵 p、旧链表 xs 和独立的可写节点 q。分离合取要求 q 与表头及旧节点不重叠。

**后置条件**　哨兵的后继为 q，q 的后继为原首地址，结果序列是 q :: xs。空表插入也在范围内。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/single_link.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
void SingleLinkListNodeInsert(SysSingleLinklistType *linklist, SysSingleLinklistType *linklist_node)
{
    linklist_node->node_next = linklist->node_next;
    linklist->node_next = linklist_node;
}
```

## 验证条件分析

- 新节点与哨兵、旧链表必须分离。两次写入后，核对新表头和原链表后缀的连接。

## 证明思路

1. 先读取原首地址，写入 q 的 node_next，再更新 p 的 node_next。展开结果链表的第一层，将 q 与未修改的旧链表组合。

## 形式规格

```coq
Definition SingleLinkListNodeInsert_spec : ident * funspec :=
  DECLARE _SingleLinkListNodeInsert
  WITH p : val, q : val, xs : list val
  PRE [ tptr node, tptr node ]
    PROP () PARAMS (p; q)
    SEP (cell p (front xs); data_at_ Tsh node q; chain cell xs)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (cell p (front (q :: xs)); chain cell (q :: xs)).
```

终检要求 `body_SingleLinkListNodeInsert` 具有以下类型。

```coq
semax_body Vprog Gprog f_SingleLinkListNodeInsert SingleLinkListNodeInsert_spec
```

## 终检依赖的逻辑假设

```text
ClassicalDedekindReals.sig_not_dec : forall P : Prop, {~ ~ P} + {~ P}
ClassicalDedekindReals.sig_forall_dec :
  forall P : nat -> Prop,
  (forall n : nat, {P n} + {~ P n}) ->
  {n : nat | ~ P n} + {forall n : nat, P n}
prop_ext : ClassicalFacts.prop_extensionality
functional_extensionality_dep :
  forall (A : Type) (B : A -> Type) (f g : forall x : A, B x),
  (forall x : A, f x = g x) -> f = g
Classical_Prop.classic : forall P : Prop, P \/ ~ P
Ensembles.Extensionality_Ensembles :
  forall (U : Type) (A B : Ensembles.Ensemble U),
  Ensembles.Same_set A B -> A = B
```

## 复查

在本模块目录执行以下命令。各文件在新目录按 Make 依赖顺序编译，原始日志保留警告与错误。

```sh
python3 ../../scripts/report.py SingleLinkListNodeInsert
```

[SingleLinkListNodeInsert.c](../annotated_C/src/SingleLinkListNodeInsert.c) · [xs_base.h](../annotated_C/src/include/xs_base.h) · [xs_klist.h](../annotated_C/src/include/xs_klist.h) · [sll.v](../lib/sll.v) · [SingleLinkListNodeInsert_clight.v](../VC/code_proof/SingleLinkListNodeInsert_clight.v) · [SingleLinkListNodeInsert_goal.v](../VC/code_proof/SingleLinkListNodeInsert_goal.v) · [SingleLinkListNodeInsert_proof_manual.v](../VC/code_proof/SingleLinkListNodeInsert_proof_manual.v) · [SingleLinkListNodeInsert_goal_check.v](../VC/code_proof/SingleLinkListNodeInsert_goal_check.v)

输入集合 SHA-256 为 `e0470a47e839c38390ee524ca5fae2ca132094a53d8daa7915d5bb27a8d587ec`。
