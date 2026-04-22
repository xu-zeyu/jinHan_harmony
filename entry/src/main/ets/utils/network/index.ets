/*
 * 网络 监听类
 * */

import { connection } from "@kit.NetworkKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { AppStorageV2 } from "@kit.ArkUI";
import { JSON } from "@kit.ArkTS";
import { WindowNetStatusWrapper } from "../index";

export class NetworkConnect {
  static netConnection = connection.createNetConnection(); // 创建 NetConnection 对象

  // 直接判断当前网络状态
  static isConnected(): boolean {
    try {
      const netHandle = connection.getDefaultNetSync();
      return !!(netHandle && netHandle.netId >= 100); // netId<100 表示无网络
    } catch (error) {
      // TODO: Implement error handling.
      return false
    }
  }


  // 注册网络状态订阅
  static register() {
    const wrapper = AppStorageV2.connect(WindowNetStatusWrapper,'WindowNetStatusWrapper', () => new WindowNetStatusWrapper())!; // 保存 windowStage 到本地
    wrapper.net_available = NetworkConnect.isConnected()
    NetworkConnect.netConnection.register((error: BusinessError) => {
      if (error) {
        console.log('netConnection 订阅失败')
      } else {
        console.log('netConnection 订阅成功')
        // 网络可用时触发
        NetworkConnect.netConnection.on('netAvailable', (data: connection.NetHandle) => {
          console.log('netConnection 网络可用', JSON.stringify(data))
          wrapper.net_available = true;
        });
        // 网络丢失时触发
        NetworkConnect.netConnection.on('netLost', () => {
          console.log('netConnection 网络不可用')
          wrapper.net_available = false;
        });
      }
    });
  }
}