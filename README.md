# 用 VST 验证 C 函数

从 [验证总表](REPORT.md) 进入模块报告，再点击函数名查看契约、C 实现、证明思路、形式规格、假设和构建日志。

## 工具链版本

下表列出通过验证时的版本。新机器上的 Agent 可按 [环境配置与验收](AGENTS.md) 准备工具链。

| 组件 | 版本 |
|---|---|
| [VST](https://github.com/PrincetonUniversity/VST/releases/tag/v2.17) | 2.17 |
| Rocq | 9.2.1 |
| Rocq Stdlib | 9.2.0 |
| [CompCert](https://github.com/AbsInt/CompCert/tree/v3.18) / clightgen | 源码标签 v3.18，工具自报 3.17 |
| OCaml | 4.14.1 |
| Menhir | 20260209 |
| Python | 3.9.6 |
| GNU Make | 3.81 |

## 项目结构

```text
VST/
├── Makefile
├── REPORT.md
├── modules/
│   ├── single_link/
│   │   ├── Makefile
│   │   ├── annotated_C/src/     # 函数源码与 include/ 下的精简头文件
│   │   ├── VC/code_proof/       # 每个函数的 Clight、规格、证明和终检
│   │   ├── lib/sll.v            # 本模块共享的链表模型
│   │   └── reports/             # 模块总表、单函数报告和日志
│   ├── double_link/
│   └── circular_area/
├── examples/incr/               # 独立的最小示例
├── scripts/                     # 共享的 Make 规则、生成与报告脚本
└── .agents/skills/              # vst-verify 入口和四个阶段 Skill
```

各模块独立保存源码、证明和报告。复用模型时再创建模块内的 `lib/`。模块的验证范围写在 `reports/scope.md`，终检时纳入模块报告。

## 验证流程

调用 [`$vst-verify`](.agents/skills/vst-verify/SKILL.md)，指定模块和函数。例如，`用 $vst-verify 验证 single_link 的 SingleLinkListGetLen`。入口负责选择起点、依次执行各阶段，并在发现问题时退回对应阶段修复。同一个 Agent 完成全部工作。

| 阶段 Skill | 主要工作 | 交付 |
|---|---|---|
| [1 规格设计](.agents/skills/vst-annotation-designing/SKILL.md) | 将需求写成契约，生成 Clight，设计循环不变式 | `foo.c`、`foo_clight.v`、`foo_goal.v`、`foo_goal_check.v` |
| [2 验证条件分析](.agents/skills/vst-vc-checking/SKILL.md) | 核对目标，逐条检查路径、资源和边界 | 有序的证明义务，发现缺口时给出依据 |
| [3 验证条件证明](.agents/skills/vst-vc-proving/SKILL.md) | 按清单证明函数体，核对定理类型 | `foo_proof_manual.v` 和必要的辅助引理 |
| [4 终检与报告](.agents/skills/vst-final-check/SKILL.md) | 从当前 C 独立复查完整目标，核对依赖假设 | `reports/foo.md`、`foo.log` 和汇总 |

查看[最小示例](examples/incr/reports/incr.md)或[带循环的链表长度证明](modules/single_link/reports/SingleLinkListGetLen.md)。详细报告列出契约、源码、验证条件、推导、形式规格和假设。终检在临时目录从头编译，结束后自动清理。

切换目标平台时，在仓库根目录执行 `python3 scripts/verify.py generate --all` 重新生成 Clight，并复核位宽和内存布局。目标平台与生成文件一致时，已有证明可直接重放终检。在模块目录执行 `python3 ../../scripts/report.py foo`，把 `foo` 换成函数名。此命令只更新本模块。在根目录执行 `python3 scripts/report.py --index` 刷新总表，或执行 `python3 scripts/report.py --all` 全量终检。

## Make 构建

| 命令 | 作用 |
|---|---|
| `make` | 编译所有模块和示例，可加 `-j4` 并行构建 |
| `make -C modules/single_link` | 只编译单链表模块 |
| `make CASE=single_link/SingleLinkListGetLen` | 编译单个函数，名称唯一时可省略模块名 |
| `make clean` | 清理模块内的 `.build/`，可用 `CASE` 限定范围 |

Make 按依赖增量编译保存的 Rocq 文件，产物位于各模块的 `.build/<函数名>/`。它不从 C 重新生成 Clight，也不更新报告。修改 C 或头文件后，应通过 Skill 重新验证。
