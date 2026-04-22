@ObservedV2
export class CustomRefreshImp {
  @Trace isRefreshing:boolean; // 下拉刷新的方法
  @Trace refreshStatus: RefreshStatus = RefreshStatus.Inactive // 下拉加载状态
  @Trace time: string = '暂未更新'
  @Trace loadingComplete: boolean = false // 是否加载完成

  constructor(isRefreshing: boolean) {
    this.isRefreshing = isRefreshing;
  }

  updateRefresh = () => {
    this.isRefreshing = false
  }
}