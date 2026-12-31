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
  目标 返回首节点地址，空表返回空指针。
  前提 调用者提供哨兵 p 和完整的有限单链表 xs，二者按分离逻辑独占。
  保证 返回 front xs。哨兵、所有节点地址及链接关系保持不变。
  推导 从哨兵读出 node_next。共享引理保证该值是指针或空值。返回值直接对应 front xs，过程中没有写操作。
  来源 single_link.c
*/
SysSingleLinklistType *SingleLinkListGetFirstNode(SysSingleLinklistType *linklist)
{
    return linklist->node_next;
}
