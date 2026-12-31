# 在新机器上配置环境

先对照 [实测版本](README.md#工具链版本) 检查现有工具链。能通过下方验收就复用。缺少依赖时，按本机环境选择包管理器和隔离方式，确保同一终端的 `PATH` 能找到 `rocq`、`clightgen`、GNU Make 和 `python3`。

1. **Rocq**　使用 opam 时，在对应 OCaml switch 中准备 `coq.9.2.1`、`rocq-stdlib.9.2.0` 和 `menhir.20260209`。保留 `coqc` 等兼容命令，供上游构建使用。
2. **CompCert**　使用 [v3.18 源码](https://github.com/AbsInt/CompCert/tree/v3.18)。选择与验证目标匹配的 64 位架构和 ABI。配置时启用 `-clightgen`，用 `-prefix` 指向当前工具链，`-coqdevdir` 指向 `$(rocq compile -where)/user-contrib/compcert`。构建并安装后，确保 Rocq 可分别导入 `compcert`、`Flocq` 和 `MenhirLib`。若后两者随源码安装在 `compcert/` 下，将其分别放到同级的 `Flocq/` 和 `MenhirLib/`。
3. **VST**　使用 [v2.17 源码](https://github.com/PrincetonUniversity/VST/tree/v2.17) 和上一步的 CompCert。在上游目录以 `BITSIZE=64` 依次构建 `veric/version.vo`、`vst progs64`，再执行 `make EXTRA_INSTALL_FILES="LICENSE VERSION VST.config" install`。若上游将已核实的 Rocq 9.2.1 误判为不匹配，仅在这次上游构建及安装中设置 `IGNORECOQVERSION=true`。

## 验收

若目标平台与存档不同，先在根目录执行 `python3 scripts/verify.py generate --all`，复核位宽和布局。然后在仓库根目录执行以下命令。

```sh
make CASE=incr
(cd examples/incr && python3 ../../scripts/report.py incr)
```

确认输出 `PASS  incr/incr`，报告中的目标与预期一致。无需提交本机工具链或缓存。

## 验证任务

从 [vst-verify](.agents/skills/vst-verify/SKILL.md) 进入，按任务读取对应阶段的 Skill。各模块独立保存源码、规格、证明和报告。Make 只负责编译与清理。验证结论以当前源码的终检和假设复核为准。
