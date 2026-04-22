import { Api, IPage, IPagePaging } from '../interface/common'
import { request } from '../utils'

export interface IBannerType {
  id: number
  url: string
  link: string
  title: string
  description: string
  sort: number
  status: string
  platform: string
  startTime: string
  endTime: string
  createTime: string
  updateTime: string
}


/**
 * 获取 Banner 列表
 */
interface IBannerPaging extends IPagePaging {

}

export const getBannerList = async (params: IBannerPaging) => {
  const res = await request<Api<IPage<IBannerType[]>>, IBannerPaging>({
    url: 'banner/list',
    method: 'get',
    params: params
  })
  return res
}
