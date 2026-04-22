import { AppStorageV2, window } from "@kit.ArkUI";
import { common } from "@kit.AbilityKit";
import { CommonUtils, WindowStageWrapper } from "..";

class app_init {
  // windowStage
  public static windowStage: window.WindowStage
  // context
  public static context: common.UIAbilityContext

  constructor(windowStage: window.WindowStage,context: common.UIAbilityContext) {
    app_init.windowStage = windowStage;
    app_init.context = context;
    const wrapper = AppStorageV2.connect(WindowStageWrapper,'WindowStageWrapper', () => new WindowStageWrapper())!; // 保存 windowStage 到本地
    wrapper.stage = windowStage
    CommonUtils.applicationProgramInit(); // 设置应用初始化参数
  }
}

export const appInit = (windowStage: window.WindowStage,context: common.UIAbilityContext) => {
  new app_init(windowStage, context)
}