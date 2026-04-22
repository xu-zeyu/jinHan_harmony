import { window } from "@kit.ArkUI";

// 持久化保存--WindowStage包装类
@ObservedV2
export class WindowStageWrapper {
  @Trace stage: window.WindowStage | null = null;
}