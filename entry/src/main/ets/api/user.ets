import { Api } from '../interface/common'
import { request } from '../utils'

export interface UserInfoType {
  userId: number
  username: string
  phone: string
  status: string
  createdTime?: string
  updatedTime?: string
  lastLoginAt?: string
  idNumber?: string
  gender?: string
}

export interface UserAuthRequest {
  idNumber: string
  realName: string
  gender: string
  validStartDate: string
  validEndDate: string
}

export const getUserInfo = async () => {
  const res = await request<Api<UserInfoType>, null>({
    url: 'user',
    method: 'get',
  })
  return res
}

export const submitUserAuth = async (data: UserAuthRequest) => {
  const res = await request<Api<number>, UserAuthRequest>({
    url: 'user/auth',
    method: 'post',
    data
  })
  return res
}
