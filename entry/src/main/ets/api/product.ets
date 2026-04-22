import { Api, IPage, IPagePaging } from '../interface/common'
import { request } from '../utils'

export interface ProductType {
  id: number
  name: string
  varietyType: number
  originPrice: number
  price: number
  activityCategory: number
  status: number
  isExcellence: number
  isShipFree: number
  title: string
  gender: number
  birthday: string
  description: string
  mainImage: string
  images: string
}

export interface ProductFindResponse {
  id: number
  name: string
  varietyType: number
  originPrice: number
  price: number
  activityCategory: number
  status: number
  isExcellence: number
  isShipFree: number
  title: string
  gender: number
  birthday: string
  description: string
  mainImage: string
  images: string
  createdTime: string
  updatedTime: string
}

/**
 * 获取商品列表（分页）
 */
interface IProductPaging extends IPagePaging {
}

export const getProductList = async (params: IProductPaging) => {
  const res = await request<Api<IPage<ProductFindResponse[]>>, IProductPaging>({
    url: 'product/page',
    method: 'get',
    params: params
  })
  return res
}

/**
 * 获取商品详情
 */
interface ProductDetailParams {
  id: number
}

export const getProductDetail = async (id: number) => {
  const res = await request<Api<ProductFindResponse>, ProductDetailParams>({
    url: `product/${id}`,
    method: 'get',
    params: { id }
  })
  return res
}
