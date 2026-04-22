import { router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import { CustomRefresh, CustomLoadMore, CustomNavBar } from '../components'
import { CustomRefreshImp } from '../imp/Refresh'
import { OrderModel, OrderItemModel } from '../model'
import { IOrder } from '../interface'
import { getOrderList, OrderListParams } from '../api'
import { JSON } from '@kit.ArkTS'
import { CommonLoadMoreStatus } from '../interface/common'

interface tabsItemType {
  label: string;
  value: string;
}

@Entry
@ComponentV2
struct OrderListPage {
  private scroller: Scroller = new Scroller()
  @Local refreshConstructor: CustomRefreshImp = new CustomRefreshImp(true)
  @Local orderList: OrderModel[] = []
  @Local currentPage: number = 1
  @Local pageSize: number = 10
  @Local loadMore: CommonLoadMoreStatus = 'load'
  @Local isLoading: boolean = true
  @Local statusFilter: string = ''
  @Local activeTabIndex: number = 0
  private tabs: tabsItemType[] = [
    { label: '全部', value: '' },
    { label: '待付款', value: 'PENDING_PAYMENT' },
    { label: '待发货', value: 'PROCESSING' },
    { label: '待收货', value: 'SHIPPED' },
    { label: '已完成', value: 'COMPLETED' }
  ]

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

  async loadOrderList() {
    this.isLoading = true
    try {
      const params: OrderListParams = {
        page: this.currentPage,
        size: this.pageSize,
        status: this.statusFilter || undefined
      }
      const response = await getOrderList(params)
      if (response.code === '200' && response.data) {
        const orders = response.data.records || []
        const orderModels = orders.map((order: IOrder) => OrderModel.fromApiData(order))
        if (this.currentPage === 1) {
          this.orderList = orderModels
        } else {
          orderModels.forEach(order => { this.orderList.push(order) })
        }
        this.loadMore = this.orderList.length >= response.data.total ? 'done' : 'load'
      } else {
        this.orderList = []
        this.loadMore = 'load'
      }
    } catch (error) {
      console.error('订单列表加载失败:', JSON.stringify(error))
      this.loadMore = 'load'
    } finally {
      this.isLoading = false
    }
  }

  async loadMoreOrders() {
    if (this.loadMore !== 'load') return
    this.loadMore = 'loading'
    this.currentPage++
    try {
      await this.loadOrderList()
    } catch (_error) {
      this.loadMore = 'load'
    }
  }

  viewOrderDetail(order: OrderModel) {
    router.pushUrl({ url: 'pages/OrderDetail', params: { orderId: order.orderId } })
  }

  goToPayment(order: OrderModel) {
    if (order.status !== 'PENDING_PAYMENT') return
    router.pushUrl({
      url: 'pages/Payment',
      params: { orderId: order.orderId, amount: order.paymentAmount || order.totalAmount }
    })
  }

  handleTabChange(index: number) {
    if (this.activeTabIndex === index) return
    this.activeTabIndex = index
    this.statusFilter = this.tabs[index].value
    this.currentPage = 1
    this.orderList = []
    this.loadOrderList()
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>
    if (params && params.status) {
      this.statusFilter = params.status
      const index = this.tabs.findIndex(tab => tab.value === params.status)
      if (index !== -1) this.activeTabIndex = index
    }
    this.loadOrderList()
  }

  @Builder
  orderItemBuilder(order: OrderModel) {
    Column({ space: 0 }) {
      Row() {
        Column({ space: 5 }) {
          Text(this.getOrderStatus(order.status))
            .fontSize(17)
            .fontWeight(700)
            .fontColor(CommonConstants.textPrimaryColor)

          Text(`订单号 ${order.orderId}`)
            .fontSize(12)
            .fontColor(CommonConstants.textSecondaryColor)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text(this.getOrderStatus(order.status))
          .fontSize(11)
          .fontWeight(600)
          .fontColor(this.getOrderStatusColor(order.status))
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor(this.getOrderStatusBg(order.status))
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 14 })

      Row().width('100%').height(1).backgroundColor('#F1E8D9')

      ForEach(order.orderItems, (item: OrderItemModel) => {
        Row({ space: 12 }) {
          Image(item.mainImage || '')
            .width(72)
            .height(72)
            .borderRadius(14)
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
              .fontSize(15)
              .fontWeight(700)
              .fontColor('#B45309')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 14, bottom: 14 })
      }, (item: OrderItemModel) => item.itemId || item.goodsId.toString())

      Row().width('100%').height(1).backgroundColor('#F1E8D9')

      Row() {
        Column({ space: 4 }) {
          Text('实付款')
            .fontSize(12)
            .fontColor(CommonConstants.textSecondaryColor)

          Row({ space: 3 }) {
            Text('¥')
              .fontSize(13)
              .fontColor('#B45309')
              .fontWeight(600)
            Text(`${(order.paymentAmount || order.totalAmount).toFixed(2)}`)
              .fontSize(21)
              .fontColor('#B45309')
              .fontWeight(700)
          }
          .alignItems(VerticalAlign.Bottom)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Button('查看详情')
          .height(36)
          .padding({ left: 18, right: 18 })
          .borderRadius(18)
          .fontSize(13)
          .fontWeight(600)
          .fontColor(CommonConstants.textPrimaryColor)
          .backgroundColor('#F4EFE5')
          .onClick(() => this.viewOrderDetail(order))

        if (order.status === 'PENDING_PAYMENT') {
          Button('立即付款')
            .height(36)
            .margin({ left: 10 })
            .padding({ left: 18, right: 18 })
            .borderRadius(18)
            .fontSize(13)
            .fontWeight(700)
            .fontColor(CommonConstants.textPrimaryColor)
            .backgroundColor(CommonConstants.softAccentColor)
            .onClick(() => this.goToPayment(order))
        }
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 14, bottom: 18 })
    }
    .width('100%')
    .backgroundColor(CommonConstants.surfaceColor)
    .borderRadius(20)
    .border({ width: 1, color: CommonConstants.borderSoftColor })
    .shadow({ radius: 14, color: 'rgba(54,45,26,0.05)', offsetX: 0, offsetY: 8 })
  }

  build() {
    Column() {
      CustomNavBar({
        title: '我的订单',
        backBgColor: CommonConstants.surfaceColor,
        titleColor: CommonConstants.textPrimaryColor
      })

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.tabs, (tab: tabsItemType, index: number) => {
            Text(tab.label)
              .fontSize(13)
              .fontWeight(this.activeTabIndex === index ? 700 : 500)
              .fontColor(this.activeTabIndex === index ? CommonConstants.textPrimaryColor :
                CommonConstants.textSecondaryColor)
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              .backgroundColor(this.activeTabIndex === index ? CommonConstants.softAccentColor : '#F4EFE5')
              .borderRadius(18)
              .onClick(() => this.handleTabChange(index))
          })
        }
        .width('auto')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      }
      .width('100%')
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .backgroundColor(CommonConstants.surfaceColor)
      .shadow({ radius: 6, color: 'rgba(54,45,26,0.04)', offsetX: 0, offsetY: 4 })

      CustomRefresh({
        refreshConstructor: this.refreshConstructor,
        onRefresh: async () => {
          this.currentPage = 1
          await this.loadOrderList()
        }
      }) {
        if (this.isLoading && this.currentPage === 1) {
          Column() {
            LoadingProgress()
              .width(36)
              .height(36)
              .color(CommonConstants.primaryColor)
            Text('加载中...')
              .fontSize(13)
              .fontColor(CommonConstants.textSecondaryColor)
              .margin({ top: 10 })
          }
          .width('100%')
          .height(300)
          .justifyContent(FlexAlign.Center)
        } else if (this.orderList.length === 0) {
          Column({ space: 12 }) {
            Text('暂无订单')
              .fontSize(15)
              .fontWeight(600)
              .fontColor(CommonConstants.textPrimaryColor)
            Text('下单后会在这里看到更清晰的订单进度。')
              .fontSize(12)
              .fontColor(CommonConstants.textSecondaryColor)
          }
          .width('100%')
          .height(400)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List({ space: 12, scroller: this.scroller }) {
            ForEach(this.orderList, (order: OrderModel) => {
              ListItem() {
                this.orderItemBuilder(order)
              }
              .padding({ left: 16, right: 16 })
            }, (order: OrderModel) => order.orderId)

            ListItem() {
              CustomLoadMore({ loadMore: this.loadMore })
            }
            .width('100%')
          }
          .width('100%')
          .height('100%')
          .padding({ top: 14, bottom: 14 })
          .onReachEnd(() => {
            if (this.orderList.length > 0) this.loadMoreOrders()
          })
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(CommonConstants.pageBgColor)
  }
}
