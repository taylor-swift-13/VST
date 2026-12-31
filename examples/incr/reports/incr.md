# incr · PASS

[模块报告](REPORT.md) · [完整构建日志](incr.log) · 2026-12-31T16:58:10+08:00 · 12.93 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　p 指向一个具有可写份额的 int，原值 x 满足 INT_MIN ≤ x < INT_MAX。

**后置条件**　同一位置保存数学整数 x + 1，调用者取回相同的权限。

本项目示例。

## C 实现

```c
void incr(int *p)
{
    *p = *p + 1;
}
```

## 验证条件分析

- 读写 p 需要可写份额。由 x < INT_MAX 推出加一不会有符号溢出，写回后须归还原份额。

## 证明思路

1. 自动引理 incr_range 通过线性整数算术证明 x + 1 可表示。随后依次证明解引用、加法和写回。INT_MAX 不满足前提。

## 形式规格

```coq
Definition incr_spec : ident * funspec :=
  DECLARE _incr
  WITH p : val, sh : share, x : Z
  PRE [ tptr tint ]
    PROP (writable_share sh; Int.min_signed <= x < Int.max_signed)
    PARAMS (p)
    SEP (data_at sh tint (Vint (Int.repr x)) p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (data_at sh tint (Vint (Int.repr (x + 1))) p).
```

终检要求 `body_incr` 具有以下类型。

```coq
semax_body Vprog Gprog f_incr incr_spec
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
python3 ../../scripts/report.py incr
```

[incr.c](../annotated_C/src/incr.c) · [incr_clight.v](../VC/code_proof/incr_clight.v) · [incr_goal.v](../VC/code_proof/incr_goal.v) · [incr_proof_auto.v](../VC/code_proof/incr_proof_auto.v) · [incr_proof_manual.v](../VC/code_proof/incr_proof_manual.v) · [incr_goal_check.v](../VC/code_proof/incr_goal_check.v)

输入集合 SHA-256 为 `e25219f237bcb1a10e0c415ed21b8ae56f5f909d515d751e0807fc089629c151`。
