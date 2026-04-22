import { router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import { OrderModel, OrderItemModel } from '../model'
import { getOrderDetail, cancelOrder } from '../api'
import { JSON } from '@kit.ArkTS'
import { CustomNavBar } from '../components'

@Entry
@ComponentV2
struct OrderDetailPage {
  @Local order: OrderModel | null = null
  @Local orderId: string = ''
  @Local isLoading: boolean = true
  @Local isCanceling: boolean = false

  formatPrice(price: number | undefined): string {
    if (price === undefined || price === null) return '¥0.00'
    return `¥${price.toFixed(2)}`
  }

  getOrderStatus(status: string): string {
    const statusMap: Record<string, string> = {
      'PENDING_PAYMENT': '待付款', 'PAID': '已付款', 'PENDING_CONFIRM': '待确认',
      'PROCESSING': '处理中', 'PENDING_SHIP': '待发货', 'SHIPPED': '已发货',
      'COMPLETED': '已完成', 'CLOSED': '已取消'
    }
    return statusMap[status] || '未知'
  }

  getOrderStatusColor(status: string): string {
    const colorMap: Record<string, string> = {
      'PENDING_PAYMENT': '#A16207', 'PAID': '#2B6F77', 'PENDING_CONFIRM': '#8C6A1F',
      'PROCESSING': '#8C6A1F', 'PENDING_SHIP': '#8C6A1F', 'SHIPPED': '#3F7D57',
      'COMPLETED': '#6D6658', 'CLOSED': '#B45309'
    }
    return colorMap[status] || CommonConstants.textSecondaryColor
  }

  getOrderStatusBg(status: string): string {
    const bgMap: Record<string, string> = {
      'PENDING_PAYMENT': '#F8EBC8', 'PAID': '#E4F1F1', 'PENDING_CONFIRM': '#F5ECD6',
      'PROCESSING': '#F5ECD6', 'PENDING_SHIP': '#F5ECD6', 'SHIPPED': '#E4F1E8',
      'COMPLETED': '#F2EEE5', 'CLOSED': '#FAE9DE'
    }
    return bgMap[status] || '#F2EEE5'
  }

  getPaymentMethodText(method: string): string {
    const methodMap: Record<string, string> = { 'WX': '微信支付', 'BANK': '银行转账', 'ZFB': '支付宝' }
    return methodMap[method] || '其他支付'
  }

  async loadOrderDetail() {
    if (!this.orderId) {
      this.isLoading = false
      return
    }
    try {
      const response = await getOrderDetail(this.orderId)
      if (response.code === '200' && response.data) {
        this.order = OrderModel.fromApiData(response.data)
      }
    } catch (error) {
      console.error('加载订单详情异常:', JSON.stringify(error))
    } finally {
      this.isLoading = false
    }
  }

  async handleCancelOrder() {
    if (!this.order || this.order.status !== 'PENDING_PAYMENT') return
    this.isCanceling = true
    try {
      const response = await cancelOrder(this.order.orderId)
      if (response.code === '200') await this.loadOrderDetail()
    } catch (error) {
      console.error('订单取消异常:', JSON.stringify(error))
    } finally {
      this.isCanceling = false
    }
  }

  goToPayment() {
    if (!this.order || this.order.status !== 'PENDING_PAYMENT') return
    router.pushUrl({
      url: 'pages/Payment',
      params: { orderId: this.order.orderId, amount: this.order.paymentAmount || this.order.totalAmount }
    })
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>
    if (params && params.orderId) {
      this.orderId = params.orderId as string
      this.loadOrderDetail()
    } else {
      this.isLoading = false
    }
  }

  @Builder
  sectionTitle(title: string) {
    Text(title)
      .fontSize(15)
      .fontWeight(700)
      .fontColor(CommonConstants.textPrimaryColor)
      .width('100%')
      .padding({ bottom: 8 })
  }

  @Builder
  infoRow(label: string, value: string, valueColor?: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(CommonConstants.textSecondaryColor)
        .layoutWeight(1)
      Text(value)
        .fontSize(13)
        .fontColor(valueColor || CommonConstants.textPrimaryColor)
        .fontWeight(valueColor ? 600 : 500)
    }
    .width('100%')
    .padding({ top: 11, bottom: 11 })
  }

  build() {
    Column() {
      CustomNavBar({
        title: '订单详情',
        isShowLeft: true,
        backBgColor: CommonConstants.surfaceColor,
        titleColor: CommonConstants.textPrimaryColor
      })

      if (this.isLoading) {
        Column() {
          LoadingProgress().width(36).height(36).color(CommonConstants.primaryColor)
          Text('加载中...').fontSize(13).fontColor(CommonConstants.textSecondaryColor).margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(CommonConstants.pageBgColor)
      } else if (this.order) {
        Scroll() {
          Column({ space: 14 }) {
            Column({ space: 12 }) {
              Row() {
                Column({ space: 6 }) {
                  Text(this.getOrderStatus(this.order.status))
                    .fontSize(22)
                    .fontWeight(800)
                    .fontColor(CommonConstants.textPrimaryColor)
                  Text(`订单号 ${this.order.orderId}`)
                    .fontSize(12)
                    .fontColor(CommonConstants.textSecondaryColor)
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Text(this.getOrderStatus(this.order.status))
                  .fontSize(11)
                  .fontWeight(600)
                  .fontColor(this.getOrderStatusColor(this.order.status))
                  .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .backgroundColor(this.getOrderStatusBg(this.order.status))
                  .borderRadius(12)
              }
              .width('100%')

              Text(this.order.status === 'PENDING_PAYMENT' ? '请尽快完成支付，系统会在支付成功后自动确认。' :
                '订单状态已更新，后续物流与确认信息会同步显示。')
                .fontSize(13)
                .fontColor('#8A7F6A')
                .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(24)
            .border({ width: 1, color: CommonConstants.borderSoftColor })
            .shadow({ radius: 16, color: 'rgba(54,45,26,0.05)', offsetX: 0, offsetY: 8 })
            .linearGradient({
              angle: 180,
              colors: [['#FFF6DF', 0], [CommonConstants.surfaceColor, 1]]
            })

            Column() {
              this.sectionTitle('商品信息')
              ForEach(this.order.orderItems, (item: OrderItemModel, index: number) => {
                Column() {
                  Row({ space: 12 }) {
                    Image(item.mainImage || '')
                      .width(78)
                      .height(78)
                      .borderRadius(16)
                      .objectFit(ImageFit.Cover)
                      .backgroundColor('#F4EFE5')

                    Column({ space: 8 }) {
                      Text(item.productName || '宠物')
                        .fontSize(14)
                        .fontWeight(600)
                        .fontColor(CommonConstants.textPrimaryColor)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })

                      Text(`数量 x${item.quantity}`)
                        .fontSize(12)
                        .fontColor(CommonConstants.textSecondaryColor)

                      Text(this.formatPrice(item.subtotal))
                        .fontSize(17)
                        .fontWeight(700)
                        .fontColor('#B45309')
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .padding({ top: 8, bottom: 8 })

                  if (this.order && index < this.order.orderItems.length - 1) {
                    Row().width('100%').height(1).backgroundColor('#F2E8D7')
                  }
                }
              }, (item: OrderItemModel) => item.itemId || item.goodsId.toString())
            }
            .width('100%')
            .padding(18)
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(20)
            .border({ width: 1, color: CommonConstants.borderSoftColor })

            Column() {
              this.sectionTitle('订单信息')
              this.infoRow('创建时间', this.order.createdTime || '--')
              Row().width('100%').height(1).backgroundColor('#F2E8D7')
              this.infoRow('订单状态', this.getOrderStatus(this.order.status), this.getOrderStatusColor(this.order.status))
              Row().width('100%').height(1).backgroundColor('#F2E8D7')
              this.infoRow('支付状态', this.order.paymentTime ? '已支付' : '未支付')
              if (this.order.paymentTime) {
                Row().width('100%').height(1).backgroundColor('#F2E8D7')
                this.infoRow('支付时间', this.order.paymentTime)
              }
              if (this.order.paymentMethod !== undefined) {
                Row().width('100%').height(1).backgroundColor('#F2E8D7')
                this.infoRow('支付方式', this.getPaymentMethodText(this.order.paymentMethod))
              }
            }
            .width('100%')
            .padding(18)
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(20)
            .border({ width: 1, color: CommonConstants.borderSoftColor })

            Column() {
              this.sectionTitle('金额明细')
              this.infoRow('商品总价', this.formatPrice(this.order.totalAmount))
              if (this.order.paymentAmount > 0 && this.order.paymentAmount !== this.order.totalAmount) {
                Row().width('100%').height(1).backgroundColor('#F2E8D7')
                this.infoRow('优惠金额', `-${this.formatPrice(this.order.totalAmount - this.order.paymentAmount)}`, '#3F7D57')
              }
              Row().width('100%').height(1).backgroundColor('#F2E8D7')
              this.infoRow('运费', '包邮', '#3F7D57')
              Row().width('100%').height(1).backgroundColor('#E9DDBF').margin({ top: 6, bottom: 6 })

              Row() {
                Text('实付款')
                  .fontSize(15)
                  .fontWeight(700)
                  .fontColor(CommonConstants.textPrimaryColor)
                  .layoutWeight(1)
                Row({ space: 2 }) {
                  Text('¥')
                    .fontSize(14)
                    .fontColor('#B45309')
                    .fontWeight(600)
                  Text(`${(this.order.paymentAmount || this.order.totalAmount).toFixed(2)}`)
                    .fontSize(24)
                    .fontColor('#B45309')
                    .fontWeight(800)
                }
                .alignItems(VerticalAlign.Bottom)
              }
              .width('100%')
            }
            .width('100%')
            .padding(18)
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(20)
            .border({ width: 1, color: CommonConstants.borderSoftColor })

            Column().height(92)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .backgroundColor(CommonConstants.pageBgColor)
      } else {
        Column({ space: 12 }) {
          Text('订单不存在或已删除').fontSize(15).fontColor(CommonConstants.textPrimaryColor)
          Text('请返回订单列表重新查看。').fontSize(12).fontColor(CommonConstants.textSecondaryColor)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .backgroundColor(CommonConstants.pageBgColor)
      }

      if (this.order && this.order.status === 'PENDING_PAYMENT') {
        Row({ space: 12 }) {
          Button(this.isCanceling ? '取消中...' : '取消订单')
            .height(46)
            .layoutWeight(1)
            .fontSize(14)
            .fontWeight(600)
            .fontColor(CommonConstants.textSecondaryColor)
            .backgroundColor('#F4EFE5')
            .borderRadius(23)
            .enabled(!this.isCanceling)
            .onClick(() => this.handleCancelOrder())

          Button('立即付款')
            .height(46)
            .layoutWeight(2)
            .fontSize(15)
            .fontColor(CommonConstants.textPrimaryColor)
            .fontWeight(700)
            .backgroundColor(CommonConstants.softAccentColor)
            .borderRadius(23)
            .shadow({ radius: 12, color: 'rgba(184,138,35,0.18)', offsetX: 0, offsetY: 6 })
            .onClick(() => this.goToPayment())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 14, bottom: 14 })
        .backgroundColor(CommonConstants.surfaceColor)
        .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)', offsetX: 0, offsetY: -2 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(CommonConstants.pageBgColor)
  }
}
