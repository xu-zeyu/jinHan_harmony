/**
 * 商品详情接口
 */
export interface IProduct {
  id: number;
  name: string;
  varietyType: number;
  originPrice: number;
  price: number;
  activityCategory: number;
  status: number;
  isExcellence: number;
  isShipFree: number;
  title: string;
  gender: number;
  birthday: string;
  description: string;
  mainImage: string;
  images: string;
  createdTime: string;
  updatedTime: string;
}
