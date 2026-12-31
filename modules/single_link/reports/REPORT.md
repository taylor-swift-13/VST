# single_link 验证报告

**5 / 5 通过**　·　VST 2.17　·　Rocq 9.2.1　·　aarch64 / macos，apple ABI，64 位小端

共享模型 [sll.v](../lib/sll.v) 将哨兵和数据节点分开。节点地址构成有限序列，末节点指向空。链接字段互不重叠，调用者持有完整权限。求长度时要求节点数不超过 UINT_MAX，头插要求新节点与旧链表分离。未验证节点外部载荷。

| 函数 | 结果 | 耗时 | 验证目标 |
|---|---|---:|---|
| [InitSingleLinkList](InitSingleLinkList.md) | PASS | 11.83s | 将哨兵的后继设为空指针。 |
| [IsSingleLinkListEmpty](IsSingleLinkListEmpty.md) | PASS | 14.02s | 空表返回 1，非空表返回 0。 |
| [SingleLinkListGetFirstNode](SingleLinkListGetFirstNode.md) | PASS | 11.16s | 返回首节点地址，空表返回空指针。 |
| [SingleLinkListGetLen](SingleLinkListGetLen.md) | PASS | 13.22s | 遍历并返回数据节点数，不计哨兵。 |
| [SingleLinkListNodeInsert](SingleLinkListNodeInsert.md) | PASS | 10.73s | 在哨兵后插入新节点，保持原序列顺序。 |

点击函数名可查看契约、C 实现、证明推导、形式规格、依赖假设与日志。耗时包含重新生成 Clight 和从头编译证明。

## 验收依据

- 从 C 重新生成 Clight 和终检文件，与存档逐字节比较。Make 在临时目录中按依赖顺序编译，终检核对 `semax_body` 的函数和规格。
- 文字说明来自 C 注释，机器检查以形式规格为准。每个函数的 `Print Assumptions` 列出标准库和 VST 所依赖的经典逻辑、外延性等假设。日志保留原始警告。
- 本模块执行 `python3 ../../scripts/report.py --all` 重做终检，省略参数仅刷新模块报告。输入摘要覆盖对应的 C 文件、精简头文件和证明源码。刷新时，输入已变化的旧结果标为“需重检”。
