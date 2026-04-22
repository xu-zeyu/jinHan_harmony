// 持久化保存--网络状态
@ObservedV2
export class WindowNetStatusWrapper {
  @Trace net_available: boolean = true;
}