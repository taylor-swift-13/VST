# InitSingleLinkList · PASS

[模块报告](REPORT.md) · [完整构建日志](InitSingleLinkList.log) · 2026-12-31T16:55:41+08:00 · 11.83 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　调用者独占一个可写的单链表头 p。旧字段允许未初始化。

**后置条件**　写入 NONE 后，p 的后继为 nullval，逻辑节点序列为空。该函数不负责释放旧节点。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/single_link.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
void InitSingleLinkList(SysSingleLinklistType *linklist)
{
    linklist->node_next = NONE;
}
```

## 验证条件分析

- 写入 node_next 无需读取旧值。确认空指针和空堆分别满足空表的表头与链表谓词。

## 证明思路

1. 一次字段写入覆盖旧值。展开 front nil 和 chain cell nil，分别得到空指针和空堆，恰好构成空表。

## 形式规格

```coq
Definition InitSingleLinkList_spec : ident * funspec :=
  DECLARE _InitSingleLinkList
  WITH p : val
  PRE [ tptr node ]
    PROP () PARAMS (p)
    SEP (data_at_ Tsh node p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (cell p (front nil); chain cell nil).
```

终检要求 `body_InitSingleLinkList` 具有以下类型。

```coq
semax_body Vprog Gprog f_InitSingleLinkList InitSingleLinkList_spec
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
python3 ../../scripts/report.py InitSingleLinkList
```

[InitSingleLinkList.c](../annotated_C/src/InitSingleLinkList.c) · [xs_base.h](../annotated_C/src/include/xs_base.h) · [xs_klist.h](../annotated_C/src/include/xs_klist.h) · [sll.v](../lib/sll.v) · [InitSingleLinkList_clight.v](../VC/code_proof/InitSingleLinkList_clight.v) · [InitSingleLinkList_goal.v](../VC/code_proof/InitSingleLinkList_goal.v) · [InitSingleLinkList_proof_manual.v](../VC/code_proof/InitSingleLinkList_proof_manual.v) · [InitSingleLinkList_goal_check.v](../VC/code_proof/InitSingleLinkList_goal_check.v)

输入集合 SHA-256 为 `11a130e1b2ba7dd8a53d81eafb77d2db44714b2f5bd47878675a15a09c14a46a`。
