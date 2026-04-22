import { Api } from '../interface/common'
import { request } from '../utils'

export interface LoginRequest {
  phone: string
  smsCode: string
  password: string
}

/**
 * 短信验证码登录
 */
export const smsLogin = async (data: LoginRequest) => {
  const res = await request<Api<string>, LoginRequest>({
    url: 'login/sms',
    method: 'POST',
    data: {
      phone: data.phone,
      smsCode: data.smsCode,
      password: data.password
    },
    headers: {
      "Content-Type": 'application/json'
    }
  })
  return res
}

/**
 * 发送短信验证码
 */

export const sendSmsCode = async (phone: string) => {
  const res = await request<Api<string>, null>({
    url: `/public/captcha/login/${phone}`,
    method: 'post',
  })
  return res
}
