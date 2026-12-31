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
  目标 将哨兵的后继设为空指针。
  前提 调用者独占一个可写的单链表头 p。旧字段允许未初始化。
  保证 写入 NONE 后，p 的后继为 nullval，逻辑节点序列为空。该函数不负责释放旧节点。
  推导 一次字段写入覆盖旧值。展开 front nil 和 chain cell nil，分别得到空指针和空堆，恰好构成空表。
  来源 single_link.c
*/
void InitSingleLinkList(SysSingleLinklistType *linklist)
{
    linklist->node_next = NONE;
}
