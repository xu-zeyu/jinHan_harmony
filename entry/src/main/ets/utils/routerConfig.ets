export interface routerType<Path extends string> {
  path: Path;
  name: string;
}

export class RouterConfig {
  static readonly HOME_URL: routerType<'pages/Index'> = { path: 'pages/Index', name: '首页' }
  static readonly SELL_ORDER_URL: routerType<'pages/SellOrder'> = { path: 'pages/SellOrder', name: '销售订单' }
  static readonly SELL_ORDER_DETAILS_URL: routerType<'OrderDetailsPage'> = { path: 'OrderDetailsPage', name: '销售订单详情' }


  static readonly PRICE_CONFIRMATION_URL: routerType<'pages/PriceConfirmation'> = { path: 'pages/PriceConfirmation', name: '调价确认函' }
  static readonly LOGIN_URL: routerType<'pages/Login'> = { path: 'pages/Login', name: '登录' }
  static readonly PRODUCT_DETAIL_URL: routerType<'pages/ProductDetail'> = { path: 'pages/ProductDetail', name: '商品详情' }
  static readonly ORDER_CREATE_URL: routerType<'pages/OrderCreate'> = { path: 'pages/OrderCreate', name: '创建订单' }
  static readonly ORDER_LIST_URL: routerType<'pages/OrderList'> = { path: 'pages/OrderList', name: '订单列表' }
  static readonly ORDER_DETAIL_URL: routerType<'pages/OrderDetail'> = { path: 'pages/OrderDetail', name: '订单详情' }
  static readonly PAYMENT_URL: routerType<'pages/Payment'> = { path: 'pages/Payment', name: '确认付款' }
  static readonly USER_AUTH_URL: routerType<'pages/UserAuth'> = { path: 'pages/UserAuth', name: '身份认证' }
  static readonly FOSTER_CARE_URL: routerType<'pages/FosterCareCreate'> = { path: 'pages/FosterCareCreate', name: '宠物寄养' }
}
