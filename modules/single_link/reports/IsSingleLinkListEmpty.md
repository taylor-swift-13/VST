# IsSingleLinkListEmpty · PASS

[模块报告](REPORT.md) · [完整构建日志](IsSingleLinkListEmpty.log) · 2026-12-31T16:55:55+08:00 · 14.02 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　哨兵 p 指向由 xs 表示的完整、有限且以空指针结尾的单链表。调用者独占这些链接字段。

**后置条件**　返回 1 当且仅当 xs 为空。调用者取回相同的哨兵和节点序列。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/single_link.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
int IsSingleLinkListEmpty(SysSingleLinklistType *linklist)
{
    return linklist->node_next == NONE;
}
```

## 验证条件分析

- 区分空序列与非空序列，证明非空时首地址不等于空指针，并在两条路径上归还原链表。

## 证明思路

1. 按 xs 是否为空分两种情况。空表的首地址为 nullval。非空表展开首节点后可知其地址是有效指针，与 NONE 比较为假。最后把首节点和余下部分重新合成原链表。

## 形式规格

```coq
Definition IsSingleLinkListEmpty_spec : ident * funspec :=
  DECLARE _IsSingleLinkListEmpty
  WITH p : val, xs : list val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (cell p (front xs); chain cell xs)
  POST [ tint ]
    PROP () RETURN (Vint (match xs with nil => Int.one | _ => Int.zero end))
    SEP (cell p (front xs); chain cell xs).
```

终检要求 `body_IsSingleLinkListEmpty` 具有以下类型。

```coq
semax_body Vprog Gprog f_IsSingleLinkListEmpty IsSingleLinkListEmpty_spec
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
python3 ../../scripts/report.py IsSingleLinkListEmpty
```

[IsSingleLinkListEmpty.c](../annotated_C/src/IsSingleLinkListEmpty.c) · [xs_base.h](../annotated_C/src/include/xs_base.h) · [xs_klist.h](../annotated_C/src/include/xs_klist.h) · [sll.v](../lib/sll.v) · [IsSingleLinkListEmpty_clight.v](../VC/code_proof/IsSingleLinkListEmpty_clight.v) · [IsSingleLinkListEmpty_goal.v](../VC/code_proof/IsSingleLinkListEmpty_goal.v) · [IsSingleLinkListEmpty_proof_manual.v](../VC/code_proof/IsSingleLinkListEmpty_proof_manual.v) · [IsSingleLinkListEmpty_goal_check.v](../VC/code_proof/IsSingleLinkListEmpty_goal_check.v)

输入集合 SHA-256 为 `940dba0e89ca7a57c562f1df4bfdcba0a8767ad24e40d4bf92d8ff4ca332cfb9`。
