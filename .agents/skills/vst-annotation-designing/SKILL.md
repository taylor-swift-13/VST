---
name: vst-annotation-designing
description: 为 VST 验证设计或审查 C 函数契约、Rocq funspec 和循环不变式，处理分析或证明阶段反馈的规格缺口。
---

# 1 规格设计

在目标模块内，先从需求说明输入域、结果关系和资源归属。只审查时，对照 C、已有契约和规格列出问题及证据，保持文件不变。

1. 保留 `annotated_C/src/foo.c` 的签名和函数体，精简声明放在同级 `include/`。按 [incr.c](../../../examples/incr/annotated_C/src/incr.c) 的注释格式写目标、前提、保证和推导，提取的内核函数注明来源。区分业务目标与避免越界、溢出所需的前提。
2. 运行 `python3 ../../scripts/verify.py generate foo`，比对签名、位宽、布局和控制流。`VC/code_proof/foo_clight.v` 和 `foo_goal_check.v` 由脚本生成，禁止手改。
3. 参照 [incr_goal.v](../../../examples/incr/VC/code_proof/incr_goal.v) 在同目录写 `foo_goal.v`。用 WITH、PRE、POST 连接逻辑值、实参、返回值与堆资源。明确外部调用契约。先查模块已有模型，共享模型放在 `lib/`，在目标中单行导入，如 `From Cases Require Export sll.`。
4. 逐个循环说明进度、取值范围、存活资源和退出条件。把算法步骤留在推导里，顶层规格只描述对调用者的承诺。

交付源文件、生成文件、`foo_spec` 和 `foo_correct`。对照需求检查空输入、极值、别名及权限，指出用户要求和实际契约的任何差异。保留用户指定的契约。
