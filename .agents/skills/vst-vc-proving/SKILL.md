---
name: vst-vc-proving
description: 按验证条件分析结果编写或修复 VST 函数体证明和辅助引理，核对 body 定理与声明的目标。
---

# 3 验证条件证明

在目标模块的 `VC/code_proof/foo_proof_manual.v` 中按分析清单证明 `body_foo : foo_correct`。把关键义务各写成一行 `(* 义务 … *)`，供报告提取。

先检查可复用的证明和引理。用 `start_function` 展开函数，按语句选用 `forward`、`forward_if`、`forward_call` 或 `forward_while`。参见[循环证明](../../../modules/single_link/VC/code_proof/SingleLinkListGetLen_proof_manual.v)。按需将自动引理放入 `foo_proof_auto.v`，函数专用定义放入 `foo_lib.v`。禁止跳过证明、增加公理或关闭检查。

运行 `python3 ../../scripts/verify.py prove foo`，用临时检查文件核对定理类型。逐项确认清单都由证明覆盖，编译成功后交给终检。

策略或引理错误在本阶段修复。遇到无法从前提推出的目标，保留原契约并交回具体子目标、位置和缺失事实。需要调整规格时从第 1 阶段重新开始。
