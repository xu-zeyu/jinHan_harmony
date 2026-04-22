import { router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import { payOrder } from '../api'
import { CustomNavBar } from '../components'

@Entry
@ComponentV2
struct PaymentPage {
  @Local orderId: string = ''
  @Local amount: number = 0
  @Local selectedPayment: number = 1
  @Local isProcessing: boolean = false
  @Local errorMsg: string = ''

  formatAmount(price: number | undefined): string {
    if (price === undefined || price === null) return '0.00'
    return price.toFixed(2)
  }

  selectPayment(type: number) {
    this.selectedPayment = type
  }

  async handleConfirmPayment() {
    if (!this.orderId) {
      this.errorMsg = '订单信息异常'
      return
    }
    this.isProcessing = true
    this.errorMsg = ''
    try {
      await new Promise<void>(resolve => setTimeout(resolve, 1500))
      const paymentMethodMap: Record<number, string> = { 1: 'WX', 2: 'ZFB', 3: 'BANK' }
      const response = await payOrder(this.orderId, paymentMethodMap[this.selectedPayment] || 'WX')
      if (response.code === '200') {
        setTimeout(() => {
          router.replaceUrl({ url: 'pages/OrderList', params: { status: 'PENDING_CONFIRM' } })
        }, 2000)
      } else {
        this.errorMsg = response.msg || '支付失败'
      }
    } catch (_error) {
      this.errorMsg = '网络异常，请重试'
    } finally {
      this.isProcessing = false
    }
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>
    if (params && params.orderId) {
      this.orderId = params.orderId as string
      this.amount = params.amount as number || 0
    }
  }

  @Builder
  infoRow(label: string, value: string, valueColor?: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor(CommonConstants.textSecondaryColor)
        .layoutWeight(1)
      Text(value)
        .fontSize(14)
        .fontWeight(600)
        .fontColor(valueColor || CommonConstants.textPrimaryColor)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  @Builder
  paymentOption(index: number, name: string, desc: string, color: string) {
    Row({ space: 14 }) {
      Column() {
        Text(index === 1 ? '微' : index === 2 ? '宝' : '余')
          .fontSize(16)
          .fontWeight(700)
          .fontColor(Color.White)
      }
      .width(42)
      .height(42)
      .borderRadius(21)
      .backgroundColor(color)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)

      Column({ space: 4 }) {
        Text(name)
          .fontSize(15)
          .fontColor(CommonConstants.textPrimaryColor)
          .fontWeight(600)
        Text(desc)
          .fontSize(12)
          .fontColor(CommonConstants.textSecondaryColor)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Stack({ alignContent: Alignment.Center }) {
        Row()
          .width(22)
          .height(22)
          .borderRadius(11)
          .border({ width: 2, color: this.selectedPayment === index ? '#B88A23' : '#D7CFBF' })
          .backgroundColor(this.selectedPayment === index ? '#B88A23' : Color.Transparent)

        if (this.selectedPayment === index) {
          Row()
            .width(8)
            .height(8)
            .borderRadius(4)
            .backgroundColor(Color.White)
        }
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .backgroundColor(this.selectedPayment === index ? '#FFF8E8' : CommonConstants.surfaceColor)
    .borderRadius(18)
    .border({ width: 1.5, color: this.selectedPayment === index ? '#E7D29C' : CommonConstants.borderSoftColor })
    .onClick(() => this.selectPayment(index))
  }

  build() {
    Column() {
      CustomNavBar({
        title: '确认付款',
        isShowLeft: true,
        backBgColor: CommonConstants.surfaceColor,
        titleColor: CommonConstants.textPrimaryColor
      })

      Scroll() {
        Column({ space: 14 }) {
          Column({ space: 8 }) {
            Text('待支付金额')
              .fontSize(13)
              .fontColor(CommonConstants.textSecondaryColor)

            Row({ space: 4 }) {
              Text('¥')
                .fontSize(24)
                .fontColor('#B45309')
                .fontWeight(600)
                .padding({ bottom: 5 })
              Text(this.formatAmount(this.amount))
                .fontSize(42)
                .fontColor('#B45309')
                .fontWeight(800)
            }
            .alignItems(VerticalAlign.Bottom)

            Text(`订单号 ${this.orderId}`)
              .fontSize(12)
              .fontColor(CommonConstants.textSecondaryColor)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text('支付完成后系统将自动更新订单状态')
              .fontSize(12)
              .fontColor('#8A7F6A')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 24, bottom: 24 })
          .backgroundColor(CommonConstants.surfaceColor)
          .borderRadius(24)
          .border({ width: 1, color: CommonConstants.borderSoftColor })
          .shadow({ radius: 16, color: 'rgba(54,45,26,0.05)', offsetX: 0, offsetY: 8 })
          .linearGradient({
            angle: 180,
            colors: [['#FFF6DF', 0], [CommonConstants.surfaceColor, 1]]
          })
          .alignItems(HorizontalAlign.Start)

          Column() {
            this.infoRow('商品金额', `¥${this.formatAmount(this.amount)}`)
            Row().width('100%').height(1).backgroundColor('#F2E8D7')
            this.infoRow('运费', '包邮', '#3F7D57')
            Row().width('100%').height(1).backgroundColor('#F2E8D7')
            this.infoRow('实付款', `¥${this.formatAmount(this.amount)}`, '#B45309')
          }
          .width('100%')
          .padding({ left: 18, right: 18, top: 6, bottom: 6 })
          .backgroundColor(CommonConstants.surfaceColor)
          .borderRadius(20)
          .border({ width: 1, color: CommonConstants.borderSoftColor })

          Column({ space: 10 }) {
            Text('选择支付方式')
              .fontSize(15)
              .fontWeight(700)
              .fontColor(CommonConstants.textPrimaryColor)
              .width('100%')

            this.paymentOption(1, '微信支付', '推荐微信用户使用', '#07C160')
            this.paymentOption(2, '支付宝', '推荐支付宝用户使用', '#1677FF')
            this.paymentOption(3, '余额支付', '使用账户余额支付', '#B88A23')
          }
          .width('100%')
          .padding(18)
          .backgroundColor(CommonConstants.surfaceColor)
          .borderRadius(20)
          .border({ width: 1, color: CommonConstants.borderSoftColor })

          if (this.errorMsg) {
            Text(this.errorMsg)
              .fontSize(13)
              .fontColor('#B45309')
              .width('100%')
              .padding({ left: 4 })
          }

          Column().height(90)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .backgroundColor(CommonConstants.pageBgColor)
      .align(Alignment.TopStart)

      Column() {
        Row() {
          Column({ space: 3 }) {
            Text('合计')
              .fontSize(12)
              .fontColor(CommonConstants.textSecondaryColor)
            Row({ space: 2 }) {
              Text('¥')
                .fontSize(15)
                .fontColor('#B45309')
                .fontWeight(600)
              Text(this.formatAmount(this.amount))
                .fontSize(24)
                .fontColor('#B45309')
                .fontWeight(800)
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button(this.isProcessing ? '支付中...' : '确认支付')
            .height(48)
            .padding({ left: 36, right: 36 })
            .borderRadius(24)
            .fontSize(16)
            .fontWeight(700)
            .fontColor(CommonConstants.textPrimaryColor)
            .backgroundColor(CommonConstants.softAccentColor)
            .enabled(!this.isProcessing)
            .shadow({ radius: 12, color: 'rgba(184,138,35,0.18)', offsetX: 0, offsetY: 6 })
            .onClick(() => this.handleConfirmPayment())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 14, bottom: 14 })
      }
      .width('100%')
      .backgroundColor(CommonConstants.surfaceColor)
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)', offsetX: 0, offsetY: -2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(CommonConstants.pageBgColor)
  }
}
