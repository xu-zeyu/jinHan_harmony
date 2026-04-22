import { AppStorageV2, router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import { getProductDetail } from '../api'
import { JSON } from '@kit.ArkTS'
import { ProductModel } from '../model'
import { CustomNavBar } from '../components'
import { WindowSizeWrapper } from '../utils'

@Entry
@ComponentV2
struct ProductDetailPage {
  @Local storage: WindowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper)!;
  @Local bottomRectHeight: number = this.storage.bottomRectHeight;
  @Local scrollY: number = 0
  @Local currentImageIndex: number = 0
  @Local isFavorite: boolean = false
  @Local isLoading: boolean = true
  @Local product: ProductModel | null = null
  @Local productId: number = 0
  @Local bgOpacity: number = 0

  get imageList(): string[] {
    if (!this.product) return []
    try {
      const images = this.product.images ? JSON.parse(this.product.images) : []
      const imageArray: string[] = Array.isArray(images) ? images : []
      return [this.product.mainImage, ...imageArray].filter(Boolean)
    } catch (e) {
      return [this.product.mainImage].filter(Boolean)
    }
  }

  async loadProductDetail() {
    if (this.productId <= 0) { this.isLoading = false; return }
    try {
      const response = await getProductDetail(this.productId)
      if (response.code === '200' && response.data) {
        this.product = ProductModel.fromApiData(response.data)
      }
    } catch (error) {
      console.error('加载商品详情异常:', JSON.stringify(error))
    } finally {
      this.isLoading = false
    }
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, number>
    if (params && params.productId) {
      this.productId = params.productId
    }
    this.loadProductDetail()
  }

  formatPrice(price: number | undefined): string {
    if (price === undefined || price === null) return '¥0.00'
    return `¥${price.toFixed(2)}`
  }

  getGenderText(gender: number): string {
    return ['未知', '公', '母'][gender] || '未知'
  }

  getAge(birthday: string): string {
    if (!birthday) return '未知'
    const diffDays = Math.ceil(Math.abs(new Date().getTime() - new Date(birthday).getTime()) / (1000 * 60 * 60 * 24))
    if (diffDays < 30) return `${diffDays}天`
    if (diffDays < 365) return `${Math.floor(diffDays / 30)}个月`
    return `${Math.floor(diffDays / 365)}岁`
  }

  handleScroll(x: number, y: number) {
    const scrollY = this.scrollY + y;
    this.scrollY = scrollY < 0 ? 0 : scrollY;
    let alpha = this.scrollY / 200;
    this.bgOpacity = Math.min(Math.max(alpha, 0), 1);
  }

  handleBuyNow() {
    if (!this.product) return
    router.pushUrl({ url: 'pages/OrderCreate', params: { productId: this.product.id } })
  }

  @Builder
  petInfoTag(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(15)
        .fontWeight(600)
        .fontColor('#111827')
      Text(label)
        .fontSize(11)
        .fontColor('#9CA3AF')
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 12, bottom: 12 })
    .backgroundColor('#F9FAFB')
    .borderRadius(10)
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      if (this.isLoading) {
        Column() {
          LoadingProgress().width(36).height(36).color(CommonConstants.primaryColor)
          Text('加载中...').fontSize(13).fontColor('#9CA3AF').margin({ top: 10 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Color.White)
      } else if (this.product) {
        Column() {
          Scroll() {
            Column() {
              // 图片轮播
              Stack({ alignContent: Alignment.BottomEnd }) {
                Swiper() {
                  ForEach(this.imageList, (imageUrl: string) => {
                    Image(imageUrl)
                      .width('100%')
                      .height(360)
                      .objectFit(ImageFit.Cover)
                  })
                }
                .index($$this.currentImageIndex)
                .indicator(
                  new DotIndicator()
                    .selectedItemWidth(16)
                    .selectedItemHeight(4)
                    .itemWidth(6)
                    .itemHeight(4)
                    .color('rgba(255,255,255,0.4)')
                    .selectedColor(CommonConstants.primaryColor)
                )
                .loop(true)
                .autoPlay(false)
                .duration(300)

                Text(`${this.currentImageIndex + 1}/${this.imageList.length}`)
                  .fontSize(11)
                  .fontColor(Color.White)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor('rgba(0,0,0,0.4)')
                  .borderRadius(10)
                  .margin({ right: 14, bottom: 14 })
              }
              .width('100%')
              .height(360)

              // 商品信息卡片
              Column({ space: 16 }) {
                // 价格和标签
                Row({ space: 8 }) {
                  Text(this.formatPrice(this.product.price))
                    .fontSize(28)
                    .fontWeight(700)
                    .fontColor('#EF4444')

                  if (this.product.originPrice > this.product.price) {
                    Text(this.formatPrice(this.product.originPrice))
                      .fontSize(14)
                      .fontColor('#D1D5DB')
                      .decoration({ type: TextDecorationType.LineThrough })
                      .padding({ bottom: 4 })
                  }

                  Blank()

                  // 收藏按钮
                  Column({ space: 2 }) {
                    Text(this.isFavorite ? '❤️' : '🤍')
                      .fontSize(22)
                    Text(this.isFavorite ? '已收藏' : '收藏')
                      .fontSize(10)
                      .fontColor(this.isFavorite ? '#EF4444' : '#9CA3AF')
                  }
                  .alignItems(HorizontalAlign.Center)
                  .onClick(() => { this.isFavorite = !this.isFavorite })
                }
                .width('100%')
                .alignItems(VerticalAlign.Bottom)

                // 标签行
                Row({ space: 6 }) {
                  if (this.product.isExcellence === 1) {
                    Text('精品')
                      .fontSize(11)
                      .fontWeight(600)
                      .fontColor('#F59E0B')
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .backgroundColor('#FEF3C7')
                      .borderRadius(8)
                  }
                  if (this.product.isShipFree === 1) {
                    Text('包邮')
                      .fontSize(11)
                      .fontWeight(600)
                      .fontColor('#10B981')
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .backgroundColor('#D1FAE5')
                      .borderRadius(8)
                  }
                }
                .width('100%')

                // 商品名称
                Column({ space: 4 }) {
                  Text(this.product.name)
                    .fontSize(20)
                    .fontWeight(700)
                    .fontColor('#111827')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  if (this.product.title) {
                    Text(this.product.title)
                      .fontSize(13)
                      .fontColor('#6B7280')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)

                // 宠物基本信息
                Row({ space: 8 }) {
                  this.petInfoTag('性别', this.getGenderText(this.product.gender))
                  this.petInfoTag('年龄', this.getAge(this.product.birthday))
                  if (this.product.birthday) {
                    this.petInfoTag('生日', this.product.birthday.substring(0, 10))
                  }
                }
                .width('100%')

                // 商品描述
                if (this.product.description) {
                  Column({ space: 8 }) {
                    Text('宠物介绍')
                      .fontSize(15)
                      .fontWeight(600)
                      .fontColor('#111827')
                      .width('100%')

                    Text(this.product.description)
                      .fontSize(14)
                      .fontColor('#6B7280')
                      .lineHeight(22)
                      .width('100%')
                  }
                  .width('100%')
                  .padding(14)
                  .backgroundColor('#F9FAFB')
                  .borderRadius(12)
                }

                Column().height(80)
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 20, bottom: 20 })
              .backgroundColor(Color.White)
              .borderRadius({ topLeft: 20, topRight: 20 })
              .margin({ top: -20 })
            }
            .width('100%')
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .onWillScroll((xOffset: number, yOffset: number, _scrollState: ScrollState) => {
            this.handleScroll(xOffset, yOffset)
          })

          // 底部操作栏
          Row({ space: 16 }) {
            Column({ space: 2 }) {
              Text('💬').fontSize(22)
              Text('咨询').fontSize(10).fontColor('#6B7280')
            }
            .alignItems(HorizontalAlign.Center)
            .onClick(() => { console.log('咨询') })

            Button('立即购买')
              .fontSize(16)
              .fontColor('#1A1A1A')
              .fontWeight(700)
              .backgroundColor(CommonConstants.primaryColor)
              .borderRadius(22)
              .layoutWeight(1)
              .height(46)
              .shadow({ radius: 8, color: 'rgba(248,209,71,0.4)', offsetX: 0, offsetY: 4 })
              .onClick(() => this.handleBuyNow())
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 12, bottom: this.bottomRectHeight + 12 })
          .backgroundColor(Color.White)
          .shadow({ radius: 8, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: -2 })
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .height('100%')

        // 顶部导航栏（透明渐变）
        CustomNavBar({ opacityBg: this.bgOpacity }).position({ top: 0 })
      } else {
        Column({ space: 12 }) {
          Text('🐾').fontSize(48)
          Text('商品不存在或已下架').fontSize(15).fontColor('#9CA3AF')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Color.White)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
