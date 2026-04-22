import { Api } from '../interface/common'
import { request } from '../utils'

export interface FosterCareCreateRequest {
  petName: string
  petType: string
  ownerName: string
  ownerPhone: string
  fosterStartDate: string
  fosterEndDate: string
  fosterPrice: number
  fosterAddress: string
  specialRequirements?: string
  remark?: string
}

export const createFosterCare = async (data: FosterCareCreateRequest) => {
  const res = await request<Api<number>, FosterCareCreateRequest>({
    url: 'foster-care/create',
    method: 'post',
    data
  })
  return res
}
