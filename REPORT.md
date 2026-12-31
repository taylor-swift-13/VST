# VST 验证总表

**8 / 8 通过**　·　aarch64 / macos，apple ABI，64 位小端　·　2026-12-31T16:58:10+08:00

| 来源 | 模块报告 | 通过数 | 独立构建 |
|---|---|---:|---|
| 内核 | [circular_area](modules/circular_area/reports/REPORT.md) | 1/1 | `make -C modules/circular_area` |
| 内核 | [double_link](modules/double_link/reports/REPORT.md) | 1/1 | `make -C modules/double_link` |
| 内核 | [single_link](modules/single_link/reports/REPORT.md) | 5/5 | `make -C modules/single_link` |
| 示例 | [incr](examples/incr/reports/REPORT.md) | 1/1 | `make -C examples/incr` |

各模块独立保存报告。点击模块，再选函数，可查看前后条件、实现、关键推导、形式规格、假设和原始构建日志。

## 结论边界

- **PASS** 表示当前输入的函数体通过 VST 部分正确性检查。**FAIL** 表示生成或证明检查失败。缺少结果及输入已变化的函数不计入通过数。
- 内核函数提取自 CRTOS。源码比对只覆盖签名和函数体，类型与宏通过模块内的精简头文件提供。结论仅限各报告标明的目标平台，不涵盖其他 ABI、完整内核、调度、并发访问或终止性。
- 总表是各模块最近一次检查的快照。根目录执行 `python3 scripts/report.py --all` 全量终检，`python3 scripts/report.py --index` 仅刷新总表。Make 只编译已保存的证明文件。

[项目结构与命令](README.md) · [证明构建规则](scripts/proof.mk)
