// 持久化保存--WindowSize包装类
@ObservedV2
export class WindowSizeWrapper {
  @Trace topSafeHeight: number = 0;
  @Trace bottomRectHeight: number = 0;
  @Trace windowWidth: number = 0;
  @Trace windowHeight: number = 0;
}