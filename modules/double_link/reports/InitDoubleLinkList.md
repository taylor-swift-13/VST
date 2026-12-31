# InitDoubleLinkList · PASS

[模块报告](REPORT.md) · [完整构建日志](InitDoubleLinkList.log) · 2026-12-31T16:55:29+08:00 · 12.46 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　调用者独占一个可写的双链表头 p，无需知道原先的两个指针值。

**后置条件**　node_next 和 node_prev 都等于 p，得到一个空的循环双链表头。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/double_link.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
void InitDoubleLinkList(DoubleLinklistType *linklist_head)
{
    linklist_head->node_next = linklist_head;
    linklist_head->node_prev = linklist_head;
}
```

## 验证条件分析

- 两个字段均需可写。第二次写入必须保持第一个字段指向同一表头。

## 证明思路

1. 先将 node_next 写为 p，再将 node_prev 写为 p。第二次写入保留第一次写入的值，最终两个字段组成 (p, p)。

## 形式规格

```coq
Definition InitDoubleLinkList_spec : ident * funspec :=
  DECLARE _InitDoubleLinkList
  WITH p : val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (data_at_ Tsh node p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (data_at Tsh node (p, p) p).
```

终检要求 `body_InitDoubleLinkList` 具有以下类型。

```coq
semax_body Vprog Gprog f_InitDoubleLinkList InitDoubleLinkList_spec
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
python3 ../../scripts/report.py InitDoubleLinkList
```

[InitDoubleLinkList.c](../annotated_C/src/InitDoubleLinkList.c) · [xs_klist.h](../annotated_C/src/include/xs_klist.h) · [InitDoubleLinkList_clight.v](../VC/code_proof/InitDoubleLinkList_clight.v) · [InitDoubleLinkList_goal.v](../VC/code_proof/InitDoubleLinkList_goal.v) · [InitDoubleLinkList_proof_manual.v](../VC/code_proof/InitDoubleLinkList_proof_manual.v) · [InitDoubleLinkList_goal_check.v](../VC/code_proof/InitDoubleLinkList_goal_check.v)

输入集合 SHA-256 为 `fa3563e1fbf070745bff89cb702a5874b0a38540243535c1a715c9f4e03f1356`。
