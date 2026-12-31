"""Record each final check and publish a source-aware verification index."""
from datetime import datetime
from hashlib import sha256
import re
import shutil
from pathlib import Path
import subprocess
import sys
import time

from verify import ROOT, MODULE, SRC, VC, libraries, resolve

REPORTS = MODULE / "reports"
REV = "531ac18e2d573e8e26ee49b64e8f369243ae048e"
KERNEL = "Ubiquitous/XiZi_IIoT_Macro/kernel"
CONTRIB = (Path(subprocess.check_output(["rocq", "compile", "-where"], text=True).strip())
           / "user-contrib") if shutil.which("rocq") else None


def toolchain_target():
    if CONTRIB is None:
        return {}
    config = CONTRIB / "compcert/compcert.config"
    if not config.exists():
        return {}
    return dict(re.findall(r"^COMPCERT_(\w+)=(.*)$", config.read_text(), re.M))


TARGET = toolchain_target()


def target_label():
    if not TARGET:
        return "本地 CompCert 未配置"
    arch = "x86_64" if TARGET["ARCH"] == "x86" and TARGET["BITSIZE"] == "64" else TARGET["ARCH"]
    endian = {"little": "小端", "big": "大端"}[TARGET["ENDIANNESS"]]
    return f'{arch} / {TARGET["SYSTEM"]}，{TARGET["ABI"]} ABI，{TARGET["BITSIZE"]} 位{endian}'


def matches_target(source):
    if not TARGET:
        return True  # An index without a toolchain describes the archived snapshots.
    ast = source.parents[2] / "VC/code_proof" / f"{source.stem}_clight.v"
    if not ast.is_file():
        return False
    info = ast.read_text().partition("End Info.")[0]
    return all(f'Definition {k} := "{TARGET[k.upper()]}".' in info for k in ("arch", "model", "abi"))


def notes(source, key):
    return re.findall(rf"^ +{key} (.+)$", source.read_text(), re.M)


def headers(path, seen, src):
    for inc in re.findall(r'^#include "([^"]+)"', path.read_text(), re.M):
        header = (src / "include" / inc).resolve()
        if header.is_relative_to(src) and header.is_file() and header not in seen:
            seen.add(header)
            headers(header, seen, src)
    return seen


def inputs(source):
    yield source
    yield from sorted(headers(source, set(), source.parent))
    yield from libraries(source)
    for suffix in ("clight", "lib", "goal", "proof_auto", "proof_manual", "goal_check"):
        path = source.parents[2] / "VC/code_proof" / f"{source.stem}_{suffix}.v"
        if path.exists():
            yield path


def fingerprint(source):
    h = sha256()
    for p in inputs(source):
        h.update(str(p.relative_to(source.parents[2])).encode() + b'\0' + sha256(p.read_bytes()).digest())
    return h.hexdigest()


def body(source):
    code = source.read_text()
    match = re.search(rf"^\w[^\n]*\b{source.stem}\(", code, re.M)
    return code[match.start():].strip() if match else code.strip()


def origin(source):
    files = notes(source, "来源")
    if not files:
        return "本项目示例。"
    path = f"{KERNEL}/thread/{files[0]}"
    repo = ROOT.parent / "crtos"
    result = "未比对上游，仅验证本地提取文件"
    if (repo / ".git").exists():
        git = subprocess.run(["git", "-C", repo, "show", f"{REV}:{path}"], capture_output=True)
        if git.returncode == 0:
            result = "签名及函数体与该提交逐字一致" if body(source).encode() in git.stdout else "内容有差异，仅验证本地提取文件"
    return f"`{path}`，提交 `{REV}`。{result}。"


def run(source):
    name = source.stem
    folder = REPORTS
    folder.mkdir(parents=True, exist_ok=True)
    digest = fingerprint(source)
    start = time.monotonic()
    proc = subprocess.run([sys.executable, ROOT / "scripts/verify.py", "check", name],
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    elapsed = time.monotonic() - start
    output = proc.stdout
    ok = proc.returncode == 0 and output.endswith(f"check PASS  {name}\n")
    if digest != fingerprint(source):
        ok = False
        output += "检测到检查期间输入变化，需重新运行。\n"
    status = "PASS" if ok else "FAIL"
    stamp = datetime.now().astimezone().isoformat(timespec="seconds")
    (folder / f"{name}.log").write_text(f"{status} {elapsed:.2f}s {stamp} {digest}\n{output}")
    goal = VC / f"{name}_goal.v"
    spec = goal.read_text().partition(f"Definition {name}_spec")[2] if goal.exists() else ""
    spec = f"Definition {name}_spec" + spec.partition("Definition Gprog")[0] if spec else "未找到规格定义"
    links = " · ".join(f"[{p.name}](../{p.relative_to(MODULE)})" for p in inputs(source))
    steps = "\n".join(f"{i}. {s}" for i, s in enumerate(notes(source, "推导"), 1))
    evidence = output.partition("Axioms:\n")[2].partition("\ncheck PASS")[0] if ok else output[-2400:]
    heading = "终检依赖的逻辑假设" if ok else "失败位置与诊断"
    command = f"python3 ../../scripts/report.py {name}"
    manual = VC / f"{name}_proof_manual.v"
    obligations = re.findall(r"\(\* 义务 (.+?) \*\)", manual.read_text()) if manual.exists() else []
    plan = "\n".join(f"- {item}" for item in obligations) or "见下方形式规格和证明脚本。"
    page = f"""# {name} · {status}

[模块报告](REPORT.md) · [完整构建日志]({name}.log) · {stamp} · {elapsed:.2f} 秒

本次终检目标为 {target_label()}。

## 契约

**前提**　{''.join(notes(source, '前提'))}

**后置条件**　{''.join(notes(source, '保证'))}

{origin(source)}

## C 实现

```c
{body(source)}
```

## 验证条件分析

{plan}

## 证明思路

{steps}

## 形式规格

```coq
{spec.strip()}
```

终检要求 `body_{name}` 具有以下类型。

```coq
semax_body Vprog Gprog f_{name} {name}_spec
```

## {heading}

```text
{evidence.strip() or output[-1200:].strip()}
```

## 复查

在本模块目录执行以下命令。各文件在新目录按 Make 依赖顺序编译，原始日志保留警告与错误。

```sh
{command}
```

{links}

输入集合 SHA-256 为 `{digest}`。
"""
    (folder / f"{name}.md").write_text(page)
    print(f"{status}  {MODULE.name}/{name}  {elapsed:.2f}s")
    if not ok:
        print(output)
    return ok


def result(source):
    log = source.parents[2] / "reports" / f"{source.stem}.log"
    if not log.exists() or not log.with_suffix(".md").exists():
        return "未检查", "—"
    status, duration, _, digest = log.read_text().splitlines()[0].split()
    if status == "PASS" and not matches_target(source):
        return "目标平台不同", "—"
    return (status, duration) if digest == fingerprint(source) else ("需重检", "—")


def module_index():
    rows = []
    passed = 0
    for src in sorted(SRC.glob("*.c")):
        status, seconds = result(src)
        passed += status == "PASS"
        title = src.stem if status == "未检查" else f"[{src.stem}]({src.stem}.md)"
        rows.append(f"| {title} | {status} | {seconds} | {''.join(notes(src, '目标'))} |")
    version = subprocess.check_output(["rocq", "--print-version"], text=True).split()[0] if CONTRIB else "未知"
    vst_version = CONTRIB / "VST/VERSION" if CONTRIB else None
    vst = vst_version.read_text().strip() if vst_version and vst_version.is_file() else "未知"
    scope_path = REPORTS / "scope.md"
    scope = scope_path.read_text().strip() if scope_path.exists() else "各函数的适用条件详见对应规格。"
    page = f"""# {MODULE.name} 验证报告

**{passed} / {len(rows)} 通过**　·　VST {vst}　·　Rocq {version}　·　{target_label()}

{scope}

| 函数 | 结果 | 耗时 | 验证目标 |
|---|---|---:|---|
""" + "\n".join(rows) + """

点击函数名可查看契约、C 实现、证明推导、形式规格、依赖假设与日志。耗时包含重新生成 Clight 和从头编译证明。

## 验收依据

- 从 C 重新生成 Clight 和终检文件，与存档逐字节比较。Make 在临时目录中按依赖顺序编译，终检核对 `semax_body` 的函数和规格。
- 文字说明来自 C 注释，机器检查以形式规格为准。每个函数的 `Print Assumptions` 列出标准库和 VST 所依赖的经典逻辑、外延性等假设。日志保留原始警告。
- 本模块执行 `python3 ../../scripts/report.py --all` 重做终检，省略参数仅刷新模块报告。输入摘要覆盖对应的 C 文件、精简头文件和证明源码。刷新时，输入已变化的旧结果标为“需重检”。
"""
    REPORTS.mkdir(exist_ok=True)
    (REPORTS / "REPORT.md").write_text(page)
    print(f"{MODULE.name}/reports/REPORT.md  {passed}/{len(rows)} PASS")


def overview():
    rows = []
    total = passed = 0
    for parent in ("modules", "examples"):
        for mk in sorted((ROOT / parent).glob("*/Makefile")):
            module = mk.parent
            sources = sorted((module / "annotated_C/src").glob("*.c"))
            successes = sum(result(src)[0] == "PASS" for src in sources)
            total += len(sources)
            passed += successes
            path = module.relative_to(ROOT)
            label = "内核" if parent == "modules" else "示例"
            title = f"[{module.name}]({path}/reports/REPORT.md)" if (module / "reports/REPORT.md").exists() else module.name
            rows.append(f"| {label} | {title} | {successes}/{len(sources)} | `make -C {path}` |")
    page = f"""# VST 验证总表

**{passed} / {total} 通过**　·　{target_label()}　·　{datetime.now().astimezone().isoformat(timespec="seconds")}

| 来源 | 模块报告 | 通过数 | 独立构建 |
|---|---|---:|---|
""" + "\n".join(rows) + """

各模块独立保存报告。点击模块，再选函数，可查看前后条件、实现、关键推导、形式规格、假设和原始构建日志。

## 结论边界

- **PASS** 表示当前输入的函数体通过 VST 部分正确性检查。**FAIL** 表示生成或证明检查失败。缺少结果及输入已变化的函数不计入通过数。
- 内核函数提取自 CRTOS。源码比对只覆盖签名和函数体，类型与宏通过模块内的精简头文件提供。结论仅限各报告标明的目标平台，不涵盖其他 ABI、完整内核、调度、并发访问或终止性。
- 总表是各模块最近一次检查的快照。根目录执行 `python3 scripts/report.py --all` 全量终检，`python3 scripts/report.py --index` 仅刷新总表。Make 只编译已保存的证明文件。

[项目结构与命令](README.md) · [证明构建规则](scripts/proof.mk)
"""
    (ROOT / "REPORT.md").write_text(page)
    print(f"REPORT.md  {passed}/{total} PASS")


if __name__ == "__main__":
    args = sys.argv[1:]
    if MODULE == ROOT:
        failed = False
        if args == ["--all"]:
            for folder in ("modules", "examples"):
                for mk in sorted((ROOT / folder).glob("*/Makefile")):
                    proc = subprocess.run([sys.executable, __file__, "--all"], cwd=mk.parent)
                    failed |= proc.returncode != 0
        elif args != ["--index"]:
            raise SystemExit("在仓库根目录使用 --all 或 --index，单函数终检请进入模块目录")
        overview()
        sys.exit(int(failed))
    if not SRC.is_dir() or len(args) > 1:
        raise SystemExit("在模块目录运行 python3 ../../scripts/report.py [函数名 | --all]")
    sources = sorted(SRC.glob("*.c")) if args == ["--all"] else [resolve(arg) for arg in args]
    failed = False
    for source in sources:
        if not run(source):
            failed = True
    module_index()
    sys.exit(int(failed))
