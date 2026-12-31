# SingleLinkListGetLen · PASS

[模块报告](REPORT.md) · [完整构建日志](SingleLinkListGetLen.log) · 2026-12-31T16:56:20+08:00 · 13.22 秒

本次终检目标为 aarch64 / macos，apple ABI，64 位小端。

## 契约

**前提**　调用者独占哨兵和有限无环链表 xs。节点数 Zlength xs 不超过 UINT_MAX。

**后置条件**　返回值是可由 32 位 unsigned int 表示的节点数，所有指针关系保持不变。

`Ubiquitous/XiZi_IIoT_Macro/kernel/thread/single_link.c`，提交 `531ac18e2d573e8e26ee49b64e8f369243ae048e`。签名及函数体与该提交逐字一致。

## C 实现

```c
unsigned int SingleLinkListGetLen(const SysSingleLinklistType *linklist)
{
    unsigned int length = 0;
    const SysSingleLinklistType *tmp_list = linklist->node_next;
    while (tmp_list != NONE)
    {
        tmp_list = tmp_list->node_next;
        length ++;
    }

    return length;
}
```

## 验证条件分析

- 入口计数为零，未访问后缀是整个 xs。每次条件判断都要求首地址是有效指针或空值。
- 非空后缀提供读取下一指针的权限。计数加一后应等于已访问节点数，并保持可恢复原链表的资源。
- 退出时后缀为空。返回值应等于原长，且能重新组合全部节点和哨兵。

## 证明思路

1. 初始时 rest = xs，计数为 0。循环不变式记录 tmp_list = front rest，length = Zlength xs − Zlength rest。分离蕴含 chain rest −∗ chain xs 保存恢复原链表所需的已访问部分。
2. 每次进入循环，非空指针排除了空后缀。读出下一指针后，rest 缩短一个节点，计数器加 1。用 Zlength_cons 和整数算术证明等式保持，再把当前节点并入已访问部分。
3. 退出时 tmp_list 为空，非空后缀与有效指针条件矛盾，所以 rest 为空。此时计数等于原节点数，消去分离蕴含即可取回完整链表。这是函数体部分正确性证明，未单独证明终止性。

## 形式规格

```coq
Definition SingleLinkListGetLen_spec : ident * funspec :=
  DECLARE _SingleLinkListGetLen
  WITH p : val, xs : list val
  PRE [ tptr node ]
    PROP (Zlength xs <= Int.max_unsigned) PARAMS (p)
    SEP (cell p (front xs); chain cell xs)
  POST [ tuint ]
    PROP () RETURN (Vint (Int.repr (Zlength xs)))
    SEP (cell p (front xs); chain cell xs).
```

终检要求 `body_SingleLinkListGetLen` 具有以下类型。

```coq
semax_body Vprog Gprog f_SingleLinkListGetLen SingleLinkListGetLen_spec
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
python3 ../../scripts/report.py SingleLinkListGetLen
```

[SingleLinkListGetLen.c](../annotated_C/src/SingleLinkListGetLen.c) · [xs_base.h](../annotated_C/src/include/xs_base.h) · [xs_klist.h](../annotated_C/src/include/xs_klist.h) · [sll.v](../lib/sll.v) · [SingleLinkListGetLen_clight.v](../VC/code_proof/SingleLinkListGetLen_clight.v) · [SingleLinkListGetLen_goal.v](../VC/code_proof/SingleLinkListGetLen_goal.v) · [SingleLinkListGetLen_proof_manual.v](../VC/code_proof/SingleLinkListGetLen_proof_manual.v) · [SingleLinkListGetLen_goal_check.v](../VC/code_proof/SingleLinkListGetLen_goal_check.v)

输入集合 SHA-256 为 `6aac029a2e22a66a85d9ed1e3cf5af222c73a8427744e325a6c433512bef9292`。
