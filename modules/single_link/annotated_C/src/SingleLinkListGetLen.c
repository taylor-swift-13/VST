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
  目标 遍历并返回数据节点数，不计哨兵。
  前提 调用者独占哨兵和有限无环链表 xs。节点数 Zlength xs 不超过 UINT_MAX。
  保证 返回值是可由 32 位 unsigned int 表示的节点数，所有指针关系保持不变。
  推导 初始时 rest = xs，计数为 0。循环不变式记录 tmp_list = front rest，length = Zlength xs − Zlength rest。分离蕴含 chain rest −∗ chain xs 保存恢复原链表所需的已访问部分。
  推导 每次进入循环，非空指针排除了空后缀。读出下一指针后，rest 缩短一个节点，计数器加 1。用 Zlength_cons 和整数算术证明等式保持，再把当前节点并入已访问部分。
  推导 退出时 tmp_list 为空，非空后缀与有效指针条件矛盾，所以 rest 为空。此时计数等于原节点数，消去分离蕴含即可取回完整链表。这是函数体部分正确性证明，未单独证明终止性。
  来源 single_link.c
*/
unsigned int SingleLinkListGetLen(const SysSingleLinklistType *linklist)
{
    unsigned int length = 0;
    const SysSingleLinklistType *tmp_list = linklist->node_next;
    while (tmp_list != NONE)
    {
        tmp_list = tmp_list->node_next;
        length ++;
    }

    return length;
}
