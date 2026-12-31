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
  目标 空表返回 1，非空表返回 0。
  前提 哨兵 p 指向由 xs 表示的完整、有限且以空指针结尾的单链表。调用者独占这些链接字段。
  保证 返回 1 当且仅当 xs 为空。调用者取回相同的哨兵和节点序列。
  推导 按 xs 是否为空分两种情况。空表的首地址为 nullval。非空表展开首节点后可知其地址是有效指针，与 NONE 比较为假。最后把首节点和余下部分重新合成原链表。
  来源 single_link.c
*/
int IsSingleLinkListEmpty(SysSingleLinklistType *linklist)
{
    return linklist->node_next == NONE;
}
