# CircularAreaReset · PASS

[模块报告](REPORT.md) · [完整构建日志](CircularAreaReset.log) · 2026-12-31T16:55:17+08:00 · 12.30 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　调用者独占一个可写的 CircularArea 描述符。规格仅持有描述符自身的存储。

**后置条件**　writeidx、readidx 和 b_status 都为 0。data_buffer、p_head、p_tail、area_length 和操作表指针保持原值。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/circular_area.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
void CircularAreaReset(CircularAreaType circular_area)
{
    circular_area->writeidx = 0;
    circular_area->readidx = 0;
    circular_area->b_status = RET_FALSE;
}
```

## 验证条件分析

- 核对三个清零字段的写权限、类型及偏移，并确认其余五个字段在每次更新后保持原值。

## 证明思路

1. 按源码顺序对两个 uint8 字段及一个 int 字段写入 0，逐次核对布局和存储类型。后置条件列出全部八个字段。未要求缓冲区内容清零，也未证明其他读写 API 的行为。

## 形式规格

```coq
Definition CircularAreaReset_spec : ident * funspec :=
  DECLARE _CircularAreaReset
  WITH p : val, buf : val, r : val, w : val, head : val, tail : val,
       capacity : val, status : val, ops : val
  PRE [ tptr area ]
    PROP () PARAMS (p)
    SEP (data_at Tsh area (buf, (r, (w, (head, (tail, (capacity, (status, ops))))))) p)
  POST [ tvoid ]
    PROP () RETURN ()
    SEP (data_at Tsh area (buf, (Vint Int.zero, (Vint Int.zero,
          (head, (tail, (capacity, (Vint Int.zero, ops))))))) p).
```

终检要求 `body_CircularAreaReset` 具有以下类型。

```coq
semax_body Vprog Gprog f_CircularAreaReset CircularAreaReset_spec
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
python3 ../../scripts/report.py CircularAreaReset
```

[CircularAreaReset.c](../annotated_C/src/CircularAreaReset.c) · [xs_base.h](../annotated_C/src/include/xs_base.h) · [xs_circular_area.h](../annotated_C/src/include/xs_circular_area.h) · [CircularAreaReset_clight.v](../VC/code_proof/CircularAreaReset_clight.v) · [CircularAreaReset_goal.v](../VC/code_proof/CircularAreaReset_goal.v) · [CircularAreaReset_proof_manual.v](../VC/code_proof/CircularAreaReset_proof_manual.v) · [CircularAreaReset_goal_check.v](../VC/code_proof/CircularAreaReset_goal_check.v)

输入集合 SHA-256 为 `cff049cbf939b17551e731d7bbfcc2074fda1c8896d56a084a724892c414ee29`。
