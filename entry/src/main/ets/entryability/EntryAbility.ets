import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { AppStorageV2, window } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { appInit, CommonUtils, NetworkConnect, PriceWrapper, WindowStageWrapper } from '../utils';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
      webview.WebviewController.initializeWebEngine()
      // 获取应用信息
      CommonUtils.getAppInfo();
    } catch (err) {
    }
  }

  onDestroy(): void {
    // 取消网络订阅
    NetworkConnect.netConnection.unregister(() => {
    })
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        return;
      }
      const priceWrapper = AppStorageV2.connect(PriceWrapper,'PriceWrapper', () => new PriceWrapper())!;
      priceWrapper.priceWebSocketData = '';
      appInit(windowStage, this.context)
      // 注册网络状态订阅
      NetworkConnect.register()
    });
  }

  onWindowStageDestroy(): void {
    const wrapper = AppStorageV2.connect(WindowStageWrapper)!;
    wrapper.stage = null;
  }

  onForeground(): void {
    // Ability has brought to foreground
  }

  onBackground(): void {
    // Ability has back to background
  }
}