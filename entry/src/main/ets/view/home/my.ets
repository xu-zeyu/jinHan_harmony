import { AppStorageV2, router } from '@kit.ArkUI';
import { getOrderList, getUserInfo } from '../../api';
import { CommonConstants } from '../../constants';
import { StoreKey, StoreLoginType } from '../../interface/store';
import { commonStore, WindowSizeWrapper } from '../../utils';
import { RouterConfig } from '../../utils/routerConfig';
import { CustomNavBar } from '../../components';

interface OrderListParams {
  status?: string;
}

@ComponentV2
export struct My {
  @Local storage: WindowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper)!;
  @Local topSafeHeight: number = this.storage.topSafeHeight;
  @Local userName: string = '宠物爱好者';
  @Local userAvatar: string = '';
  @Local userPhone: string = '';
  @Local isLoggedIn: boolean = false;
  @Local userStatus: string = '';
  @Local pendingPaymentCount: number = 0;
  @Local pendingShipmentCount: number = 0;
  @Local pendingReceiptCount: number = 0;
  @Local completedOrderCount: number = 0;
  @Local totalOrderCount: number = 0;
  @Local scrollY: number = 0;
  @Local navOpacity: number = 0;

  aboutToAppear(): void {
    this.loadMyData();
  }

  async loadMyData() {
    try {
      const token = await commonStore<StoreLoginType>(StoreKey.loginStore).getStoreInfo();
      this.isLoggedIn = !!token.accessToken;
      if (!this.isLoggedIn) {
        this.userName = '点击登录';
        this.userPhone = '';
        this.userStatus = '';
        this.pendingPaymentCount = 0;
        this.pendingShipmentCount = 0;
        this.pendingReceiptCount = 0;
        this.completedOrderCount = 0;
        this.totalOrderCount = 0;
        return;
      }
      const responses = await Promise.all([
        getUserInfo(),
        getOrderList({ page: 1, size: 50 })
      ]);
      const userInfoResponse = responses[0];
      const orderResponse = responses[1];
      if (userInfoResponse.code === '200' && userInfoResponse.data) {
        this.userName = userInfoResponse.data.username || '宠物爱好者';
        this.userPhone = userInfoResponse.data.phone || '';
        this.userStatus = userInfoResponse.data.status || '';
      }
      if (orderResponse.code === '200' && orderResponse.data) {
        const orders = orderResponse.data.records || [];
        this.pendingPaymentCount = orders.filter(item => item.status === 'PENDING_PAYMENT').length;
        this.pendingShipmentCount = orders.filter(item =>
        item.status === 'PENDING_SHIP' || item.status === 'PAID' || item.status === 'PENDING_CONFIRM').length;
        this.pendingReceiptCount = orders.filter(item => item.status === 'SHIPPED').length;
        this.completedOrderCount = orders.filter(item => item.status === 'COMPLETED').length;
        this.totalOrderCount = orders.length;
      }
    } catch (_error) {
      console.error('加载我的页面数据失败');
    }
  }

  handleScroll(xOffset: number, yOffset: number) {
    const nextScroll = this.scrollY + yOffset;
    this.scrollY = nextScroll < 0 ? 0 : nextScroll;
    const alpha = this.scrollY / 90;
    if (alpha < 0) {
      this.navOpacity = 0;
    } else if (alpha > 1) {
      this.navOpacity = 1;
    } else {
      this.navOpacity = alpha;
    }
  }

  navigateToOrderList(status?: string) {
    if (!this.isLoggedIn) {
      router.pushUrl({ url: RouterConfig.LOGIN_URL.path });
      return;
    }
    const params: OrderListParams = status ? { status } : {};
    router.pushUrl({ url: RouterConfig.ORDER_LIST_URL.path, params });
  }

  handleProfileClick() {
    if (!this.isLoggedIn) {
      router.pushUrl({ url: RouterConfig.LOGIN_URL.path });
    }
  }

  requireLoginThen(path: string) {
    if (!this.isLoggedIn) {
      router.pushUrl({ url: RouterConfig.LOGIN_URL.path });
      return;
    }
    router.pushUrl({ url: path });
  }

  handleAuthClick() {
    if (!this.isLoggedIn) {
      router.pushUrl({ url: RouterConfig.LOGIN_URL.path });
      return;
    }
    router.pushUrl({ url: RouterConfig.USER_AUTH_URL.path });
  }

  getAuthStatusText(): string {
    const statusMap: Record<string, string> = {
      'UNAUTHENTICATED': '未认证',
      'UNDER_REVIEW': '审核中',
      'COMPLETED': '已认证',
      'REJECTED': '未通过'
    };
    return statusMap[this.userStatus] || '去认证';
  }

  getAuthStatusColor(): string {
    const colorMap: Record<string, string> = {
      'UNAUTHENTICATED': '#B7791F',
      'UNDER_REVIEW': '#2F6B7A',
      'COMPLETED': '#3C7A53',
      'REJECTED': '#B45309'
    };
    return colorMap[this.userStatus] || '#B7791F';
  }

  getAuthStatusBg(): string {
    const bgMap: Record<string, string> = {
      'UNAUTHENTICATED': '#F9EFD8',
      'UNDER_REVIEW': '#E5F1F3',
      'COMPLETED': '#E5F4EA',
      'REJECTED': '#FBE7D8'
    };
    return bgMap[this.userStatus] || '#F9EFD8';
  }

  @Builder
  sectionCard(title: string, actionText?: string, onAction?: () => void) {
    Column({ space: 0 }) {
      Row() {
        Text(title)
          .fontSize(16)
          .fontWeight(700)
          .fontColor(CommonConstants.textPrimaryColor)
        Blank()
        if (actionText) {
          Text(actionText)
            .fontSize(13)
            .fontColor(CommonConstants.textSecondaryColor)
            .onClick(() => {
              if (onAction) {
                onAction();
              }
            })
        }
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 10 })
    }
    .width('100%')
  }

  @Builder
  orderBadge(icon: Resource, label: string, count: number, status?: string) {
    Column({ space: 8 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Row() {
          Image(icon)
            .width(26)
            .height(26)
            .objectFit(ImageFit.Fill)
        }
        .width(50)
        .height(50)
        .borderRadius(16)
        .backgroundColor('#F6F1E6')
        .justifyContent(FlexAlign.Center)

        if (count > 0) {
          Text(count > 99 ? '99+' : count.toString())
            .fontSize(9)
            .fontWeight(700)
            .fontColor(Color.White)
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .backgroundColor('#B45309')
            .borderRadius(8)
            .translate({ x: 6, y: -4 })
        }
      }

      Text(label)
        .fontSize(12)
        .fontColor(CommonConstants.textSecondaryColor)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 16, bottom: 16 })
    .onClick(() => this.navigateToOrderList(status))
  }

  @Builder
  menuItem(icon: Resource, title: string, desc: string, onClick: () => void) {
    Row({ space: 14 }) {
      Row() {
        Image(icon)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Fill)
      }
      .width(42)
      .height(42)
      .borderRadius(14)
      .backgroundColor('#F6F1E6')
      .justifyContent(FlexAlign.Center)

      Column({ space: 4 }) {
        Text(title)
          .fontSize(14)
          .fontWeight(600)
          .fontColor(CommonConstants.textPrimaryColor)
        Text(desc)
          .fontSize(12)
          .fontColor(CommonConstants.textSecondaryColor)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text('›')
        .fontSize(18)
        .fontColor('#C6BDAE')
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .onClick(onClick)
  }

  build() {
    Stack() {
      Scroll() {
        Column({ space: 0 }) {
          Column() {
            Column({ space: 20 }) {
              Row() {
                Text('我的')
                  .fontSize(28)
                  .fontWeight(800)
                  .fontColor(CommonConstants.textPrimaryColor)
                Blank()
                Text(`${this.totalOrderCount} 单`)
                  .fontSize(13)
                  .fontColor(CommonConstants.accentDeepColor)
                  .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                  .backgroundColor('#F7E7B9')
                  .borderRadius(14)
              }
              .width('100%')
              .padding({ top: this.topSafeHeight + 20 })

              Row({ space: 14 }) {
                Stack() {
                  if (this.userAvatar) {
                    Image(this.userAvatar)
                      .width(70)
                      .height(70)
                      .borderRadius(35)
                      .objectFit(ImageFit.Cover)
                  } else {
                    Image($r('app.media.avatar'))
                      .width(70)
                      .height(70)
                      .borderRadius(35)
                      .objectFit(ImageFit.Fill)
                  }
                }
                .width(70)
                .height(70)
                .borderRadius(35)
                .border({ width: 3, color: 'rgba(255,255,255,0.55)' })

                Column({ space: 8 }) {
                  Text(this.userName)
                    .fontSize(20)
                    .fontWeight(700)
                    .fontColor(CommonConstants.textPrimaryColor)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  if (this.isLoggedIn && this.userPhone) {
                    Text(this.userPhone)
                      .fontSize(13)
                      .fontColor('#5F594D')
                  } else {
                    Text('登录后查看订单与认证信息')
                      .fontSize(13)
                      .fontColor('#5F594D')
                  }

                  if (this.isLoggedIn) {
                    Text(this.getAuthStatusText())
                      .fontSize(11)
                      .fontWeight(600)
                      .fontColor(this.getAuthStatusColor())
                      .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                      .backgroundColor(this.getAuthStatusBg())
                      .borderRadius(12)
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Text('›')
                  .fontSize(22)
                  .fontColor('#7C7364')
              }
              .width('100%')
              .padding(18)
              .backgroundColor('rgba(255,253,248,0.72)')
              .borderRadius(24)
              .border({ width: 1, color: 'rgba(255,255,255,0.65)' })
              .shadow({ radius: 18, color: 'rgba(90,74,33,0.08)', offsetX: 0, offsetY: 10 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => this.handleProfileClick())
            }
            .width('100%')
            .padding({ left: 18, right: 18, bottom: 26 })
          }
          .width('100%')
          .linearGradient({
            angle: 180,
            colors: [['#F6D782', 0], ['#FBF2DB', 0.45], ['#F7F4EE', 1]]
          })

          Column({ space: 14 }) {
            Column({ space: 0 }) {
              this.sectionCard('我的订单', '查看全部 ›', (): void => this.navigateToOrderList())

              Row() {
                this.orderBadge($r('app.media.ic_order_pending_payment'), '待付款', this.pendingPaymentCount,
                  'PENDING_PAYMENT')
                Column().width(1).height(42).backgroundColor('#F0E7D9')
                this.orderBadge($r('app.media.ic_order_pending_shipment'), '待发货', this.pendingShipmentCount,
                  'PROCESSING')
                Column().width(1).height(42).backgroundColor('#F0E7D9')
                this.orderBadge($r('app.media.ic_order_pending_receipt'), '待收货', this.pendingReceiptCount, 'SHIPPED')
                Column().width(1).height(42).backgroundColor('#F0E7D9')
                this.orderBadge($r('app.media.ic_order_completed'), '已完成', this.completedOrderCount, 'COMPLETED')
              }
              .width('100%')
              .padding({ bottom: 6 })
            }
            .width('100%')
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(22)
            .border({ width: 1, color: CommonConstants.borderSoftColor })
            .shadow({ radius: 12, color: 'rgba(54,45,26,0.05)', offsetX: 0, offsetY: 6 })

            Column({ space: 0 }) {
              this.sectionCard('常用服务')
              this.menuItem(
                $r('app.media.ic_settings'),
                '身份认证',
                this.isLoggedIn ? `当前状态：${this.getAuthStatusText()}` : '登录后进行身份认证',
                (): void => this.handleAuthClick()
              )
              Row().width('100%').height(1).backgroundColor('#F4EBDD').padding({ left: 74 })
              this.menuItem(
                $r('app.media.ic_customer_service'),
                '宠物寄养',
                '提交寄养需求，快速安排照护服务',
                (): void => this.requireLoginThen(RouterConfig.FOSTER_CARE_URL.path)
              )
            }
            .width('100%')
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(22)
            .border({ width: 1, color: CommonConstants.borderSoftColor })
            .shadow({ radius: 12, color: 'rgba(54,45,26,0.05)', offsetX: 0, offsetY: 6 })

            Column({ space: 0 }) {
              this.sectionCard('更多功能')
              this.menuItem($r('app.media.ic_favorite'), '我的收藏', '查看你关注过的宠物与商品', () => {
              })
              Row().width('100%').height(1).backgroundColor('#F4EBDD').padding({ left: 74 })
              this.menuItem($r('app.media.ic_address'), '收货地址', '管理收货信息，结算时更高效', () => {
              })
              Row().width('100%').height(1).backgroundColor('#F4EBDD').padding({ left: 74 })
              this.menuItem($r('app.media.ic_coupon'), '优惠券', '查看可用优惠，减少下单成本', () => {
              })
              Row().width('100%').height(1).backgroundColor('#F4EBDD').padding({ left: 74 })
              this.menuItem($r('app.media.service_sys'), '客服中心', '订单、售后与平台问题咨询', () => {
              })
              Row().width('100%').height(1).backgroundColor('#F4EBDD').padding({ left: 74 })
              this.menuItem($r('app.media.ic_settings'), '设置', '账号安全、通知与偏好设置', () => {
              })
            }
            .width('100%')
            .backgroundColor(CommonConstants.surfaceColor)
            .borderRadius(22)
            .border({ width: 1, color: CommonConstants.borderSoftColor })
            .shadow({ radius: 12, color: 'rgba(54,45,26,0.05)', offsetX: 0, offsetY: 6 })

            Column().height(this.storage.bottomRectHeight + 96)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12 })
          .backgroundColor(CommonConstants.pageBgColor)
        }
        .width('100%')
      }
      .width(CommonConstants.FULL_WIDTH)
      .height(CommonConstants.FULL_HEIGHT)
      .scrollBar(BarState.Off)
      .backgroundColor(CommonConstants.pageBgColor)
      .align(Alignment.TopStart)
      .onWillScroll((xOffset: number, yOffset: number, _scrollState: ScrollState) => {
        this.handleScroll(xOffset, yOffset);
      })

      Column() {
        CustomNavBar({
          title: '我的',
          isShowLeft: false,
          backBgColor: CommonConstants.surfaceColor,
          opacityBg: this.navOpacity,
          titleColor: CommonConstants.textPrimaryColor
        })
        Row()
          .width('100%')
          .height(1)
          .backgroundColor(CommonConstants.borderSoftColor)
          .opacity(this.navOpacity)
      }
      .width('100%')
    }
    .width(CommonConstants.FULL_WIDTH)
    .height(CommonConstants.FULL_HEIGHT)
    .backgroundColor(CommonConstants.pageBgColor)
  }
}
