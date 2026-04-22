// 引入
import axios, {
  AxiosError,
  AxiosRequestConfig,
  AxiosResponse,
  InternalAxiosRequestConfig
} from '@ohos/axios';
import { promptAction, router } from '@kit.ArkUI';
import { commonStore, EnvConfig } from './index';
import { RouterConfig } from './routerConfig';
import { StoreKey, StoreLoginType } from '../interface/store';
import { JSON } from '@kit.ArkTS';

// 配置 axios

const instance = axios.create({
  baseURL: EnvConfig.config().api,
  timeout: 10000,
})

//请求拦截器
instance.interceptors.request.use(
  async (config: InternalAxiosRequestConfig) => {
    // 配置项 url 请求地址, methods 请求方法, 请求头headers 请求参数 等等
    const token = await commonStore<StoreLoginType>(StoreKey.loginStore).getStoreInfo()
    if (token.accessToken && token.accessToken !== '') {
      config.headers.Authorization = "Bearer " + token.accessToken
    }
    return config;
  },
  (error: AxiosError) => {
    Promise.reject(error);
  },
);


instance.interceptors.response.use(
  (response: AxiosResponse) => {
    console.log('AxiosResponse', JSON.stringify(response))
    if (response.data.code !== '200') {
      let errorMsg:string = response.data.msg || '请求失败';
      showError(errorMsg);
      return Promise.reject(new Error(errorMsg));
    }
    return response.data;
  },
  async (error: AxiosError) => {
    console.log('AxiosResponse error', JSON.stringify(error))
    if (error.response) {
      const response: AxiosResponse = error.response
      if (response.status === 401) {
        new axios.Cancel()
        const routerState = router.getState()
        if (routerState.path != RouterConfig.LOGIN_URL.path) {
          router.clear()
          router.replaceUrl({
            url: RouterConfig.LOGIN_URL.path
          })
        }
      }else {
        if (response.data.msg) {
          showError(response.data.msg)
        }
      }
    }

    if (error.toString().includes('Network Error')) {
      showError('网络异常')
    }
    
    if (error.code === 'ECONNABORTED' || error.message?.includes('timeout')) {
      showError('请求超时，请稍后重试')
    }
    
    return Promise.reject(error);
  },
);

const showError = (message: string) => {
  promptAction.showToast({
    message: message,
    duration: 1000,
    bottom: 150
  })
}

export function request<DataModel = null, DataParams = null>(config: AxiosRequestConfig<DataParams>) {
  return instance<null, DataModel>(config)
}

