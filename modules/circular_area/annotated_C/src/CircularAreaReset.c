/*
* Copyright (c) 2020 AIIT XUOS Lab
* XiUOS is licensed under Mulan PSL v2.
* You can use this software according to the terms and conditions of the Mulan PSL v2.
* You may obtain a copy of Mulan PSL v2 at:
*        http://license.coscl.org.cn/MulanPSL2
* THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
* EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
* MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
* See the Mulan PSL v2 for more details.
*/

#include "xs_circular_area.h"

/*@
  目标 清零读写索引和状态，保留其余字段。
  前提 调用者独占一个可写的 CircularArea 描述符。规格仅持有描述符自身的存储。
  保证 writeidx、readidx 和 b_status 都为 0。data_buffer、p_head、p_tail、area_length 和操作表指针保持原值。
  推导 按源码顺序对两个 uint8 字段及一个 int 字段写入 0，逐次核对布局和存储类型。后置条件列出全部八个字段。未要求缓冲区内容清零，也未证明其他读写 API 的行为。
  来源 circular_area.c
*/
void CircularAreaReset(CircularAreaType circular_area)
{
    circular_area->writeidx = 0;
    circular_area->readidx = 0;
    circular_area->b_status = RET_FALSE;
}
