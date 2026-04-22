import { router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import LoadingDialog from '@lyb/loading-dialog';
import { ProductModel } from '../model'
import { createOrder, OrderCreateRequest } from '../api'
import { JSON } from '@kit.ArkTS'
import { getProductDetail } from '../api'
import { CustomNavBar } from '../components'

@Entry
@ComponentV2
struct OrderCreatePage {
  @Local product: ProductModel | null = null
  @Local productId: number = 0
  @Local isSubmitting: boolean = false
  @Local errorMsg: string = ''

  get totalPrice(): number {
    return this.product?.price || 0
  }

  formatPrice(price: number | undefined): string {
    if (price === undefined || price === null) return '¥0.00'
    return `¥${price.toFixed(2)}`
  }

  async handleCreateOrder() {
    if (!this.product) return
    this.isSubmitting = true
    LoadingDialog.showLoading({ textColor: CommonConstants.primaryColor, msg: '' })
    try {
      const request: OrderCreateRequest = { goodsId: this.product.id, quantity: 1 }
      const response = await createOrder(request)
      if (response.code === '200' && response.data) {
        setTimeout(() => {
          router.replaceUrl({ url: 'pages/Index', params: { activeTab: 4 } })
        }, 1500)
      } else {
        this.errorMsg = response.msg || '订单创建失败'
      }
    } catch (error) {
    } finally {
      this.isSubmitting = false
      LoadingDialog.hide()
    }
  }

  async loadProductDetail() {
    if (this.productId <= 0) {
      this.errorMsg = '商品ID异常'
      return
    }
    try {
      const response = await getProductDetail(this.productId)
      if (response.code === '200' && response.data) {
        this.product = ProductModel.fromApiData(response.data)
      } else {
        this.errorMsg = response.msg || '商品加载失败'
      }
    } catch (error) {
      this.errorMsg = '网络异常，请重试'
    }
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, Object>
    if (params && params.productId) {
      this.productId = params.productId as number
      this.loadProductDetail()
    } else {
      this.errorMsg = '商品信息异常'
    }
  }

  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#6B7280')
        .layoutWeight(1)
      Text(value)
        .fontSize(14)
        .fontColor('#111827')
        .fontWeight(500)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  build() {
    Column() {
      CustomNavBar({ title: '确认订单', isShowLeft: true })

      if (this.product) {
        Scroll() {
          Column({ space: 12 }) {
            // 商品信息卡片
            Row({ space: 14 }) {
              Image(this.product.mainImage)
                .width(88)
                .height(88)
                .borderRadius(12)
                .objectFit(ImageFit.Cover)
                .backgroundColor('#F3F4F6')

              Column({ space: 6 }) {
                Text(this.product.name)
                  .fontSize(15)
                  .fontWeight(600)
                  .fontColor('#111827')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                if (this.product.title) {
                  Text(this.product.title)
                    .fontSize(12)
                    .fontColor('#9CA3AF')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }

                Row({ space: 6 }) {
                  Text(this.formatPrice(this.product.price))
                    .fontSize(18)
                    .fontWeight(700)
                    .fontColor('#EF4444')

                  if (this.product.originPrice > this.product.price) {
                    Text(this.formatPrice(this.product.originPrice))
                      .fontSize(12)
                      .fontColor('#D1D5DB')
                      .decoration({ type: TextDecorationType.LineThrough })
                  }
                }
                .alignItems(VerticalAlign.Bottom)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(14)

            // 订单信息
            Column() {
              this.infoRow('购买数量', '1只')
              Row().width('100%').height(1).backgroundColor('#F9FAFB')
              this.infoRow('配送方式', '快递配送')
              Row().width('100%').height(1).backgroundColor('#F9FAFB')
              this.infoRow('运费', this.product.isShipFree === 1 ? '包邮' : '到付')
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
            .backgroundColor(Color.White)
            .borderRadius(14)

            // 温馨提示
            Column({ space: 8 }) {
              Row({ space: 6 }) {
                Text('📦')
                  .fontSize(14)
                Text('温馨提示')
                  .fontSize(14)
                  .fontWeight(600)
                  .fontColor('#374151')
              }
              .width('100%')

              Text('活体宠物运输需要特殊包装，请耐心等待发货。收到宠物后请及时检查健康状况，如有问题请在24小时内联系客服。')
                .fontSize(13)
                .fontColor('#6B7280')
                .lineHeight(20)
                .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFBEB')
            .borderRadius(14)
            .border({ width: 1, color: '#FDE68A' })

            if (this.errorMsg) {
              Text(this.errorMsg)
                .fontSize(13)
                .fontColor('#EF4444')
                .width('100%')
                .padding({ left: 4 })
            }

            Column().height(80)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .backgroundColor('#F3F4F6')
      } else {
        Column() {
          LoadingProgress()
            .width(36)
            .height(36)
            .color(CommonConstants.primaryColor)
          Text('加载商品信息...')
            .fontSize(13)
            .fontColor('#9CA3AF')
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F3F4F6')
      }

      // 底部结算栏
      Column() {
        Row() {
          Column({ space: 2 }) {
            Text('合计')
              .fontSize(12)
              .fontColor('#9CA3AF')
            Row({ space: 2 }) {
              Text('¥')
                .fontSize(14)
                .fontColor('#EF4444')
                .fontWeight(600)
              Text(`${this.totalPrice.toFixed(2)}`)
                .fontSize(22)
                .fontColor('#EF4444')
                .fontWeight(700)
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('提交订单')
            .fontSize(15)
            .fontColor('#1A1A1A')
            .fontWeight(700)
            .backgroundColor(CommonConstants.primaryColor)
            .borderRadius(22)
            .height(44)
            .padding({ left: 32, right: 32 })
            .enabled(!this.isSubmitting)
            .shadow({ radius: 8, color: 'rgba(248,209,71,0.4)', offsetX: 0, offsetY: 4 })
            .onClick(() => this.handleCreateOrder())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
      }
      .width('100%')
      .backgroundColor(Color.White)
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: -2 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F3F4F6')
  }
}
