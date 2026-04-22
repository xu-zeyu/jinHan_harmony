import { IOrder, IOrderItem } from '../interface';

/**
 * 订单明细项 Model
 */
@ObservedV2
export class OrderItemModel implements IOrderItem {
  @Trace itemId: string = '';
  @Trace orderId: string = '';
  @Trace goodsId: number = 0;
  @Trace productName: string = '';
  @Trace quantity: number = 1;
  @Trace fixedPrice: number = 0;
  @Trace subtotal: number = 0;
  @Trace mainImage: string = '';

  constructor(data?: Partial<IOrderItem>) {
    if (data) {
      this.itemId = data.itemId ?? '';
      this.orderId = data.orderId ?? '';
      this.goodsId = data.goodsId ?? 0;
      this.productName = data.productName ?? '';
      this.quantity = data.quantity ?? 1;
      this.fixedPrice = data.fixedPrice ?? 0;
      this.subtotal = data.subtotal ?? 0;
      this.mainImage = data.mainImage ?? '';
    }
  }

  static fromApiData(data: IOrderItem): OrderItemModel {
    return new OrderItemModel({
      itemId: data.itemId || '',
      orderId: data.orderId || '',
      goodsId: data.goodsId || 0,
      productName: data.productName || '',
      quantity: data.quantity || 1,
      fixedPrice: data.fixedPrice || 0,
      subtotal: data.subtotal || 0,
      mainImage: data.mainImage || ''
    });
  }
}

/**
 * 订单 Model 类（响应式）- 与后端 Orders 实体对应
 */
@ObservedV2
export class OrderModel implements IOrder {
  @Trace orderId: string = '';
  @Trace userId: number = 0;
  @Trace address: string = '';
  @Trace totalAmount: number = 0;
  @Trace paymentAmount: number = 0;
  @Trace status: string = '';
  @Trace paymentMethod: string = '';
  @Trace paymentTime: string = '';
  @Trace createdTime: string = '';
  @Trace updatedTime: string = '';
  @Trace orderItems: OrderItemModel[] = [];

  constructor(data?: Partial<IOrder>) {
    if (data) {
      this.orderId = data.orderId ?? '';
      this.userId = data.userId ?? 0;
      this.address = data.address ?? '';
      this.totalAmount = data.totalAmount ?? 0;
      this.paymentAmount = data.paymentAmount ?? 0;
      this.status = data.status ?? '';
      this.paymentMethod = data.paymentMethod ?? '';
      this.paymentTime = data.paymentTime ?? '';
      this.createdTime = data.createdTime ?? '';
      this.updatedTime = data.updatedTime ?? '';
      
      // 转换 orderItems
      if (data.orderItems && data.orderItems.length > 0) {
        this.orderItems = data.orderItems.map(item => OrderItemModel.fromApiData(item));
      } else {
        this.orderItems = [];
      }
    }
  }

  // 从API响应数据创建Model实例
  static fromApiData(data: IOrder): OrderModel {
    return new OrderModel({
      orderId: data.orderId || '',
      userId: data.userId || 0,
      address: data.address || '',
      totalAmount: data.totalAmount || 0,
      paymentAmount: data.paymentAmount || 0,
      status: data.status || '',
      paymentMethod: data.paymentMethod || '',
      paymentTime: data.paymentTime || '',
      createdTime: data.createdTime || '',
      updatedTime: data.updatedTime || '',
      orderItems: data.orderItems || []
    });
  }
}
