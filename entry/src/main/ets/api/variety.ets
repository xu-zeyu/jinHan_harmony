import { Api } from '../interface/common'
import { request } from '../utils'

// 品种接口返回数据类型
export interface VarietyType {
  id: number
  name: string
  iconUrl: string
  minPrice: number
  sortOrder: number
  status: number
  createTime: string
  updateTime: string
}

/**
 * 获取热门品种列表（前8条）
 */
export const getHotVarietyList = async () => {
  const res = await request<Api<VarietyType[]>, null>({
    url: 'variety/hot',
    method: 'get'
  })
  return res
}
