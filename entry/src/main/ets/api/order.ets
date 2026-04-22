import { Api, IPage, IPagePaging } from '../interface/common'
import { request } from '../utils'
import { IOrderCreateRequest } from '../interface'
import { IOrder } from '../interface'

/**
 * 订单创建请求
 */
export interface OrderCreateRequest extends IOrderCreateRequest {
  goodsId: number
  quantity?: number
}

/**
 * 订单ID参数
 */
export interface OrderIdParams {
  orderId: string
}

/**
 * 订单列表参数
 */
export interface OrderListParams extends IPagePaging {
  status?: string
}

/**
 * 创建订单
 */
export const createOrder = async (data: OrderCreateRequest) => {
  const res = await request<Api<string>, OrderCreateRequest>({
    url: 'order/create',
    method: 'post',
    data: {
      goodsId: data.goodsId,
      quantity: data.quantity || 1
    }
  })
  return res
}

/**
 * 获取订单列表（分页）
 */
export const getOrderList = async (params: OrderListParams) => {
  const res = await request<Api<IPage<IOrder[]>>, OrderListParams>({
    url: 'order/page',
    method: 'get',
    params: params
  })
  return res
}

/**
 * 查询订单详情
 */
export const getOrderDetail = async (orderId: string) => {
  const res = await request<Api<IOrder>, OrderIdParams>({
    url: `order/${orderId}`,
    method: 'get',
    params: { orderId }
  })
  return res
}

/**
 * 取消订单
 */
export const cancelOrder = async (orderId: string) => {
  const res = await request<Api<void>, OrderIdParams>({
    url: 'order/cancel',
    method: 'post',
    data: { orderId }
  })
  return res
}

/**
 * 订单支付
 */
interface GeneratedTypeLiteralInterface_1 {
  orderId: string;
  paymentMethod: string;
}

export const payOrder = async (orderId: string, paymentMethod: string) => {
  const res = await request<Api<void>, GeneratedTypeLiteralInterface_1>({
    url: 'order/pay',
    method: 'post',
    data: {
      orderId,
      paymentMethod
    }
  })
  return res
}
