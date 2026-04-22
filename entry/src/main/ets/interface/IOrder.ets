/**
 * 订单明细项（商品信息）- 与后端 OrderItem 实体对应
 */
export interface IOrderItem {
  itemId?: string;              // 明细ID
  orderId?: string;             // 订单号
  goodsId: number;              // 商品ID
  productName: string;          // 商品名称（对应数据库 product_name 字段）
  quantity: number;             // 数量
  fixedPrice: number;           // 单价（对应数据库 fixed_price 字段）
  subtotal: number;             // 小计（对应数据库 subtotal 字段）
  mainImage?: string;           // 商品主图（扩展字段）
}

/**
 * 订单接口 - 与后端 Orders 实体对应
 */
export interface IOrder {
  orderId: string;              // 订单号，主键
  userId: number;               // 用户ID
  address: string;              // 收货地址
  totalAmount: number;          // 订单总金额
  paymentAmount: number;        // 实际支付金额
  status: string;               // 订单状态（对应 OrderStatusEnum 的 name：PENDING_PAYMENT/PAID/PENDING_CONFIRM/PROCESSING/SHIPPED/COMPLETED/CLOSED）
  paymentMethod?: string;       // 支付方式（对应 PaymentMethodEnum 的 name：WX/BANK/ZFB）
  paymentTime?: string;         // 支付时间
  createdTime?: string;         // 创建时间
  updatedTime?: string;         // 更新时间
  orderItems: IOrderItem[];     // 订单商品明细列表
}

/**
 * 订单创建请求接口
 */
export interface IOrderCreateRequest {
  goodsId: number;
  quantity?: number;
}
