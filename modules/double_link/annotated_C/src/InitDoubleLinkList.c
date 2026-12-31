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
  目标 把双链表头的两个指针都指向自身。
  前提 调用者独占一个可写的双链表头 p，无需知道原先的两个指针值。
  保证 node_next 和 node_prev 都等于 p，得到一个空的循环双链表头。
  推导 先将 node_next 写为 p，再将 node_prev 写为 p。第二次写入保留第一次写入的值，最终两个字段组成 (p, p)。
  来源 double_link.c
*/
void InitDoubleLinkList(DoubleLinklistType *linklist_head)
{
    linklist_head->node_next = linklist_head;
    linklist_head->node_prev = linklist_head;
}
