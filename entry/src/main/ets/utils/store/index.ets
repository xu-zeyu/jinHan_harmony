// 操作首选项的类并定义token 存储的 key和类型
import preferences from '@ohos.data.preferences'
import { JSON } from '@kit.ArkTS'
import { StoreKey } from '../../interface/store';

class Store<T extends object> {
  key: StoreKey;

  constructor(key:StoreKey) {
    this.key = key
  }

  // 获取首选项实例
  getStore() {
    return preferences.getPreferences(getContext(this), { name: this.key })
  }

  // 定义 token 存储相关方法：设置、获取和删除
  // 1. store.put存储

  async setStore(data: T) {
    const store = await this.getStore()
    try {
      await store.put(this.key, JSON.stringify(data))
      await store.flush() //持久化 应用杀掉之后依旧保存
    } catch (error) {
      // TODO: Implement error handling.
    }

  }

  // 2. store.get获取

  async getStoreInfo() {
    const store = await this.getStore()
    const info = await store.get(this.key, '{}') as string
    return JSON.parse(info) as T
  }

  // 3. store.delete删除
  async delStore() {
    const store = await this.getStore()
    store.delete(this.key)
    await store.flush() // 保存
  }

  // 4. store.flush持久化

}

export const commonStore = <T extends object>(storeKey:StoreKey) => {
  return new Store<T>(storeKey)
}