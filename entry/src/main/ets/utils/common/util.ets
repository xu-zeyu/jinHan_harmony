import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { promptAction, window, KeyboardAvoidMode, display, AppStorageV2, router } from '@kit.ArkUI';
import { buffer, JSON } from '@kit.ArkTS';
import { fileIo } from '@kit.CoreFileKit';
import { bundleManager } from '@kit.AbilityKit';
import { pushService } from '@kit.PushKit';
import { WindowSizeWrapper, WindowStageWrapper } from '../wrapper';
import { commonStore } from '../store';
import { StoreKey, StoreLoginType } from '../../interface/store';

export class CommonUtils {
  static timer: number | null = null;
  // 防抖
  static debounce = (func: () => void, delay: number = 300, immediate: boolean = false) => {
    if (CommonUtils.timer != null) {
      clearTimeout(CommonUtils.timer)
    }
    // 立即执行
    if (immediate) {
      let callNow = !CommonUtils.timer;
      CommonUtils.timer = setTimeout(() => {
        CommonUtils.timer = null;
      }, delay)
      if (callNow) {
        typeof func === 'function' && func()
      }
    } else {
      CommonUtils.timer = setTimeout(() => {
        typeof func === 'function' && func()
      }, delay)
    }
  }
  // 复制
  static copy = (value: string) => {
    let pasteData: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, value);
    let systemPasteBoard: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
    systemPasteBoard.setData(pasteData)
      .then(() => {
        promptAction.showToast({
          message: '已复制',
          duration: 1000,
          alignment: Alignment.Center
        })
      })
      .catch((err: BusinessError) => {
        console.error(`Failed to set pastedata. Code: ${err.code}, message: ${err.message}`);
      })
  }
  /*
   * 设置屏幕方向  横屏/竖屏
   *
   * @see type 屏幕方向 window.Orientation
   * */
  static setPreferred = async (type: window.Orientation) => {
    // 获取主窗口
    const stageWrapper: WindowStageWrapper = AppStorageV2.connect(WindowStageWrapper)!;
    const windowStage = stageWrapper.stage!
    try {
      const mainWin: window.Window = windowStage.getMainWindowSync();
      await mainWin.setPreferredOrientation(type);
    } catch (error) {
      console.log('Failed', JSON.stringify(error));
    }
  }
  /*
   * 应用程序  初始化设置
   * */
  static applicationProgramInit = () => {
    // 获取主窗口
    const stageWrapper: WindowStageWrapper = AppStorageV2.connect(WindowStageWrapper)!;
    const windowStage = stageWrapper.stage!
    try {
      let windowClass: window.Window = windowStage.getMainWindowSync(); // 获取应用主窗口
      const common = new CommonUtils();
      common.setFullScreen(windowClass)
      common.getWindowSize(windowClass)
      CommonUtils.keyboardAvoid()
    } catch {
    }
  }
  /*
   *  键盘避让
   *  KeyboardAvoidMode.RESIZE：虚拟键盘抬起时压缩页面大小为减去键盘的高度
   *  KeyboardAvoidMode.OFFSET：虚拟键盘抬起时把页面上抬直到露出光标
   * */
  static keyboardAvoid = () => {
    // 获取主窗口
    const stageWrapper: WindowStageWrapper = AppStorageV2.connect(WindowStageWrapper)!;
    const windowStage = stageWrapper.stage!
    try {
      windowStage.getMainWindowSync().getUIContext().setKeyboardAvoidMode(KeyboardAvoidMode.OFFSET);
    } catch (error) {
      // TODO: Implement error handling.
    }
  }

  /*
   * windowClass.setWindowSystemBarEnable(["status"])设置竖屏模式
   *  windowClass.setWindowLayoutFullScreen  设置窗口布局为沉浸式布局(全屏)
   * windowClass.setPreferredOrientation  设置窗口只显示状态栏
   * */
  async setFullScreen(windowClass: window.Window) {
    // 获取状态栏和导航栏的高度
    windowClass.on("avoidAreaChange", (data) => {
      if (data.type == window.AvoidAreaType.TYPE_SYSTEM) {
        // 将状态栏的高度保存在AppStorage中
        const windowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper, () => new WindowSizeWrapper())!
        windowSizeWrapper.topSafeHeight = px2vp(data.area.topRect.height)
      }
    })
    try {
      await windowClass.setWindowLayoutFullScreen(true)
      await windowClass.setPreferredOrientation(window.Orientation.PORTRAIT)
    } catch (error) {
      // TODO: Implement error handling.
    }

  }

  // 应用设置
  getWindowSize(windowClass: window.Window | undefined) {
    // 获取屏幕宽高
    const windowRect = windowClass?.getWindowProperties().windowRect;
    // 2. 获取布局避让遮挡的区域
    let indicator_type = window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR; //导航条
    let cutout_type = window.AvoidAreaType.TYPE_SYSTEM; //状态栏

    let indicatorArea = windowClass?.getWindowAvoidArea(indicator_type);
    let cutoutArea = windowClass?.getWindowAvoidArea(cutout_type); // 将屏幕宽高保存在AppStorage中
    let bottomRectHeight = indicatorArea?.bottomRect.height; // 获取到导航条区域的高度
    let topSafeHeight = cutoutArea?.topRect.height; // 获取状态栏和导航栏的高度
    const windowWidth = windowRect?.width
    const windowHeight = windowRect?.height

    // 将状态保存在AppStorage中
    const windowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper, () => new WindowSizeWrapper())!
    windowSizeWrapper.topSafeHeight = px2vp(topSafeHeight)
    windowSizeWrapper.bottomRectHeight = px2vp(bottomRectHeight)
    windowSizeWrapper.windowWidth = px2vp(windowWidth)
    windowSizeWrapper.windowHeight = px2vp(windowHeight)
  }

  /*
 *  获取应用信息
 * */
  static getAppInfo = async () => {
    try {
      let flag = bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_SIGNATURE_INFO;
      let bundleInfo = bundleManager.getBundleInfoForSelfSync(flag)
      let appVersion = bundleInfo.versionName
      let appId = bundleInfo.signatureInfo.appId;
      let fingerprint = bundleInfo.signatureInfo.fingerprint;
      let appIdentifier = bundleInfo.signatureInfo.appIdentifier;

      // 将app版本信息保存在AppStorage中
      AppStorage.setOrCreate("appVersion", appVersion);

      // 推送
      // 获取Push Token
      const pushToken: string = await pushService.getToken();
      console.log('pushToken', pushToken)

      console.log('canOpenLink', bundleManager.canOpenLink("WgNews://business"))

    } catch (err) {
      let e: BusinessError = err as BusinessError;
    }
  }
  // 获取屏幕宽度
  static screen_weight = () => {
    return display.getDefaultDisplaySync().width / display.getDefaultDisplaySync().scaledDensity;
  }
  // 获取屏幕高度
  static screen_height = () => {
    return display.getDefaultDisplaySync().height / display.getDefaultDisplaySync().scaledDensity;
  }
  static screen_direction = () => display.getDefaultDisplaySync().orientation

  // 沙箱文件转base64   filePath--->沙箱临时路径
  static async imageToBase64(filePath: string): Promise<string> {
    try {
      // 打开文件
      const file = fileIo.openSync(filePath, fileIo.OpenMode.READ_ONLY)
      // 读取文件内容到 ArrayBuffer
      const stat = fileIo.statSync(filePath);
      const arrayBuffer = new ArrayBuffer(stat.size);
      fileIo.readSync(file.fd, arrayBuffer);
      // 将 ArrayBuffer 转为 Buffer 并编码为 Base64
      const dataBuffer = buffer.from(arrayBuffer);
      const base64String = dataBuffer.toString('base64');
      fileIo.closeSync(file);
      return base64String; // 返回纯 Base64 字符串
    } catch (e) {
      return '';
    }
  }

  // app 是否登录
  static async appIsLogin() {
    const token = await commonStore<StoreLoginType>(StoreKey.loginStore).getStoreInfo()
    if (token?.accessToken) {
      return true
    } else {
      return false
    }
  }

  // 页面白名单
  static whiteList: string[] = ['pages/Login', 'pages/Verify']
  // 判断当前是否在白名单页面钟
  static pathIsWhite = () => {
    const currentPath = router.getState()
    return CommonUtils.whiteList.includes(currentPath.path)
  }
  /**
   * 判断两个时间戳是否超过指定分钟数
   * @param t1 时间戳1 (毫秒)
   * @param t2 时间戳2 (毫秒)
   * @param minutes 阈值分钟数（默认5分钟）
   * @returns 是否超过阈值
   */
  static isTimeExceeded = (t1: number, t2: number, minutes = 5): boolean => {
    // 1. 转换为毫秒（BigInt计算避免溢出）
    const timestampMs1 = Number(t1 / 1_000_000);
    const timestampMs2 = Number(t2 / 1_000_000);

    // 2. 计算毫秒差值
    const diffMs = Math.abs(timestampMs2 - timestampMs1);
    return diffMs > minutes * 60 * 1000;
  }
}


// 判断是否开盘
export const isOpenMarket = (type: "FOLLOW" | "SELF", hxjOpen:boolean, sassOpen:boolean) => {
  if (type === 'FOLLOW') {
    return hxjOpen
  }
  return sassOpen
}