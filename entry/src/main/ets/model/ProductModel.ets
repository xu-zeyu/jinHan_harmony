import { IProduct } from '../interface';

/**
 * 商品详情 Model 类（响应式）
 */
@ObservedV2
export class ProductModel implements IProduct {
  @Trace id: number = 0;
  @Trace name: string = '';
  @Trace varietyType: number = 0;
  @Trace originPrice: number = 0;
  @Trace price: number = 0;
  @Trace activityCategory: number = 0;
  @Trace status: number = 0;
  @Trace isExcellence: number = 0;
  @Trace isShipFree: number = 0;
  @Trace title: string = '';
  @Trace gender: number = 0;
  @Trace birthday: string = '';
  @Trace description: string = '';
  @Trace mainImage: string = '';
  @Trace images: string = '[]';
  @Trace createdTime: string = '';
  @Trace updatedTime: string = '';

  constructor(data?: Partial<IProduct>) {
    if (data) {
      this.id = data.id ?? 0;
      this.name = data.name ?? '';
      this.varietyType = data.varietyType ?? 0;
      this.originPrice = data.originPrice ?? 0;
      this.price = data.price ?? 0;
      this.activityCategory = data.activityCategory ?? 0;
      this.status = data.status ?? 0;
      this.isExcellence = data.isExcellence ?? 0;
      this.isShipFree = data.isShipFree ?? 0;
      this.title = data.title ?? '';
      this.gender = data.gender ?? 0;
      this.birthday = data.birthday ?? '';
      this.description = data.description ?? '';
      this.mainImage = data.mainImage ?? '';
      this.images = data.images ?? '[]';
      this.createdTime = data.createdTime ?? '';
      this.updatedTime = data.updatedTime ?? '';
    }
  }

  // 从API响应数据创建Model实例
  static fromApiData(data: Partial<IProduct>): ProductModel {
    return new ProductModel({
      id: data.id || 0,
      name: data.name || '',
      varietyType: data.varietyType || 0,
      originPrice: data.originPrice || 0,
      price: data.price || 0,
      activityCategory: data.activityCategory || 0,
      status: data.status || 0,
      isExcellence: data.isExcellence || 0,
      isShipFree: data.isShipFree || 0,
      title: data.title || '',
      gender: data.gender || 0,
      birthday: data.birthday || '',
      description: data.description || '',
      mainImage: data.mainImage || '',
      images: data.images || '[]',
      createdTime: data.createdTime || '',
      updatedTime: data.updatedTime || ''
    });
  }
}
