# SingleLinkListGetFirstNode · PASS

[模块报告](REPORT.md) · [完整构建日志](SingleLinkListGetFirstNode.log) · 2026-12-31T16:56:06+08:00 · 11.16 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　调用者提供哨兵 p 和完整的有限单链表 xs，二者按分离逻辑独占。

**后置条件**　返回 front xs。哨兵、所有节点地址及链接关系保持不变。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/single_link.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
SysSingleLinklistType *SingleLinkListGetFirstNode(SysSingleLinklistType *linklist)
{
    return linklist->node_next;
}
```

## 验证条件分析

- 哨兵字段必须可读。分别核对空表和非空表的返回地址，并保留原节点序列。

## 证明思路

1. 从哨兵读出 node_next。共享引理保证该值是指针或空值。返回值直接对应 front xs，过程中没有写操作。

## 形式规格

```coq
Definition SingleLinkListGetFirstNode_spec : ident * funspec :=
  DECLARE _SingleLinkListGetFirstNode
  WITH p : val, xs : list val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (cell p (front xs); chain cell xs)
  POST [ tptr node ]
    PROP () RETURN (front xs)
    SEP (cell p (front xs); chain cell xs).
```

终检要求 `body_SingleLinkListGetFirstNode` 具有以下类型。

```coq
semax_body Vprog Gprog f_SingleLinkListGetFirstNode SingleLinkListGetFirstNode_spec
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
python3 ../../scripts/report.py SingleLinkListGetFirstNode
```

[SingleLinkListGetFirstNode.c](../annotated_C/src/SingleLinkListGetFirstNode.c) · [xs_base.h](../annotated_C/src/include/xs_base.h) · [xs_klist.h](../annotated_C/src/include/xs_klist.h) · [sll.v](../lib/sll.v) · [SingleLinkListGetFirstNode_clight.v](../VC/code_proof/SingleLinkListGetFirstNode_clight.v) · [SingleLinkListGetFirstNode_goal.v](../VC/code_proof/SingleLinkListGetFirstNode_goal.v) · [SingleLinkListGetFirstNode_proof_manual.v](../VC/code_proof/SingleLinkListGetFirstNode_proof_manual.v) · [SingleLinkListGetFirstNode_goal_check.v](../VC/code_proof/SingleLinkListGetFirstNode_goal_check.v)

输入集合 SHA-256 为 `a5a3ba35dc8d16b2d08b1ebd0d0d5888d7ea81554b9816fdb5668d1f108470f1`。
