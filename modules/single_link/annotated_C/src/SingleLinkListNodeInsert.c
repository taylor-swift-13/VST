/*
* Copyright (c) 2020 AIIT XUOS Lab
* XiUOS  is licensed under Mulan PSL v2.
* You can use this software according to the terms and conditions of the Mulan PSL v2.
* You may obtain a copy of Mulan PSL v2 at:
*        http://license.coscl.org.cn/MulanPSL2
* THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
* EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
* MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
* See the Mulan PSL v2 for more details.
*/

#include "xs_klist.h"

/*@
  目标 在哨兵后插入新节点，保持原序列顺序。
  前提 调用者独占哨兵 p、旧链表 xs 和独立的可写节点 q。分离合取要求 q 与表头及旧节点不重叠。
  保证 哨兵的后继为 q，q 的后继为原首地址，结果序列是 q :: xs。空表插入也在范围内。
  推导 先读取原首地址，写入 q 的 node_next，再更新 p 的 node_next。展开结果链表的第一层，将 q 与未修改的旧链表组合。
  来源 single_link.c
*/
void SingleLinkListNodeInsert(SysSingleLinklistType *linklist, SysSingleLinklistType *linklist_node)
{
    linklist_node->node_next = linklist->node_next;
    linklist->node_next = linklist_node;
}
