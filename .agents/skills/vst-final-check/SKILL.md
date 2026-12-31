---
name: vst-final-check
description: 用当前 C 源码独立复查已有 VST 证明、依赖假设和报告。适用于终检、单函数重放或模块批量复查。
---

# 4 终检与报告

在目标模块执行 `python3 ../../scripts/report.py foo`。脚本在临时目录重新生成 Clight 和终检文件，与存档比较，编译当前证明并独立核对 `body_foo` 的完整 `semax_body Vprog Gprog f_foo foo_spec` 类型。此阶段只更新报告，不改源码、规格或证明。

- 核对退出码、`reports/foo.log` 的终检结果和 `Print Assumptions`。检查是否引入了未解释的假设。
- 复核 `reports/foo.md` 的目标平台、来源、契约、验证条件、推导和形式规格。只对本次检查的目标 ABI 给出结论。明确部分正确性、外部契约及未覆盖情形。文字说明与形式结论不一致时指出差异。
- 失败时保留日志。输入过期回到 1，目标不符回到 2，证明错误回到 3。修复后重新终检。

单函数执行会更新本模块 `reports/REPORT.md`。在仓库根目录运行 `python3 scripts/report.py --index` 刷新总表。批量终检在模块内用 `python3 ../../scripts/report.py --all`，仓库全量用 `python3 scripts/report.py --all`。刷新汇总本身不能证明函数正确。
