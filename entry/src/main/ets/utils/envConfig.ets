import BuildProfile from "BuildProfile"


export interface EnvConfigType {
  api: string,
  ws: string,
  webUrl: string
}

export class EnvConfig {
  static env: string = `BuildProfile.BUILD_MODE_NAME:${BuildProfile.BUILD_MODE_NAME}`
  static devEnv: EnvConfigType = {
    api: 'http://192.168.9.142:8088/',
    ws: 'ws://192.168.9.142:8088/realtime',
    webUrl: 'http://test.beijingzxj.com/'
  }
  static masterEnv: EnvConfigType = {
    api: 'http://192.168.9.142:8088/',
    ws: 'ws://192.168.9.142:8088/realtime',
    webUrl: 'https://shop.beijingzxj.com/'
  }
  static config = (): EnvConfigType => {
    if (EnvConfig?.env == 'BuildProfile.BUILD_MODE_NAME:debug') {
      return EnvConfig.devEnv
    }
    return EnvConfig.masterEnv
  }
}