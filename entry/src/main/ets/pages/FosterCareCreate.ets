import { promptAction, router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import { CustomNavBar } from '../components'
import { commonStore } from '../utils'
import { StoreKey, StoreLoginType } from '../interface/store'
import { createFosterCare, getUserInfo } from '../api'

@Entry
@ComponentV2
struct FosterCareCreatePage {
  @Local petName: string = ''
  @Local petType: string = 'CAT'
  @Local ownerName: string = ''
  @Local ownerPhone: string = ''
  @Local fosterStartDate: string = ''
  @Local fosterEndDate: string = ''
  @Local fosterPrice: string = '99'
  @Local fosterAddress: string = ''
  @Local specialRequirements: string = ''
  @Local remark: string = ''
  @Local submitting: boolean = false

  aboutToAppear(): void {
    this.bootstrap()
  }

  async bootstrap() {
    const token = await commonStore<StoreLoginType>(StoreKey.loginStore).getStoreInfo()
    if (!token.accessToken) {
      router.replaceUrl({ url: 'pages/Login' })
      return
    }
    await this.prefillUserInfo()
  }

  async prefillUserInfo() {
    try {
      const response = await getUserInfo()
      if (response.code === '200' && response.data) {
        this.ownerName = response.data.username || ''
        this.ownerPhone = response.data.phone || ''
      }
    } catch (error) {
      console.error('加载用户资料失败')
    }
  }

  get petTypeText(): string {
    const petTypeTextMap: Record<string, string> = {
      "CAT": '猫咪',
      "DOG": '狗狗',
      "BIRD": '鸟类',
      "RABBIT": '兔子',
      "OTHER": '其他'
    }
    return petTypeTextMap[this.petType] || '宠物'
  }

  isFormValid(): boolean {
    if (!this.petName.trim()) {
      promptAction.showToast({ message: '请输入宠物名称', duration: 1200, bottom: 120 })
      return false
    }
    if (!this.ownerName.trim() || !this.ownerPhone.trim()) {
      promptAction.showToast({ message: '请完善联系人信息', duration: 1200, bottom: 120 })
      return false
    }
    if (!this.fosterStartDate.trim() || !this.fosterEndDate.trim()) {
      promptAction.showToast({ message: '请输入寄养时间', duration: 1200, bottom: 120 })
      return false
    }
    if (!this.fosterAddress.trim()) {
      promptAction.showToast({ message: '请输入寄养地址', duration: 1200, bottom: 120 })
      return false
    }
    return true
  }

  async handleSubmit() {
    if (!this.isFormValid() || this.submitting) {
      return
    }
    this.submitting = true
    try {
      const response = await createFosterCare({
        petName: this.petName,
        petType: this.petType,
        ownerName: this.ownerName,
        ownerPhone: this.ownerPhone,
        fosterStartDate: this.fosterStartDate,
        fosterEndDate: this.fosterEndDate,
        fosterPrice: Number(this.fosterPrice || '0'),
        fosterAddress: this.fosterAddress,
        specialRequirements: this.specialRequirements,
        remark: this.remark
      })
      if (response.code === '200') {
        promptAction.showToast({ message: '寄养申请已提交', duration: 1200, bottom: 120 })
        setTimeout(() => router.back(), 500)
      }
    } catch (error) {
      console.error('提交寄养申请失败')
    } finally {
      this.submitting = false
    }
  }

  @Builder
  inputBlock(label: string, placeholder: string, value: string, onChange: (value: string) => void,
    type: InputType = InputType.Normal) {
    Column({ space: 8 }) {
      Text(label).fontSize(13).fontWeight(500).fontColor('#4B5563')
      TextInput({ text: value, placeholder })
        .type(type)
        .fontSize(14)
        .fontColor('#111827')
        .placeholderColor('#9CA3AF')
        .backgroundColor('#F8F9FB')
        .borderRadius(14)
        .padding({
          left: 14,
          right: 14,
          top: 12,
          bottom: 12
        })
        .onChange(onChange)
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }

  @Builder
  petTypeChip(label: string, value: string) {
    Text(label)
      .fontSize(14)
      .fontWeight(500)
      .fontColor(this.petType === value ? '#1A1A1A' : '#6B7280')
      .padding({
        left: 16,
        right: 16,
        top: 10,
        bottom: 10
      })
      .backgroundColor(this.petType === value ? '#F8D147' : '#F3F4F6')
      .borderRadius(22)
      .onClick(() => {
        this.petType = value
      })
  }

  build() {
    Column() {
      CustomNavBar({
        title: '宠物寄养',
        isShowLeft: true
      })

      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 10 }) {
            Text('安心托管，细致照护').fontSize(20).fontWeight(700).fontColor('#1A1A1A')
            Text('填写宠物和寄养信息后，我们会尽快安排专人联系你确认。')
              .fontSize(13)
              .lineHeight(20)
              .fontColor('#6B7280')
          }
          .width('100%')
          .padding(20)
          .borderRadius(22)
          .linearGradient({
            direction: GradientDirection.Right,
            colors: [['#FFF7CC', 0], ['#FFFFFF', 1]]
          })

          Column({ space: 16 }) {
            this.inputBlock('宠物名称', '例如 Lucky', this.petName, (value: string) => {
              this.petName = value
            })

            Column({ space: 8 }) {
              Text('宠物类型').fontSize(13).fontWeight(500).fontColor('#4B5563')
              Row({ space: 10 }) {
                this.petTypeChip('猫咪', 'CAT')
                this.petTypeChip('狗狗', 'DOG')
                this.petTypeChip('鸟类', 'BIRD')
              }
              .width('100%')

              Row({ space: 10 }) {
                this.petTypeChip('兔子', 'RABBIT')
                this.petTypeChip('其他', 'OTHER')
              }
              .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            this.inputBlock('联系人', '请输入联系人姓名', this.ownerName, (value: string) => {
              this.ownerName = value
            })
            this.inputBlock('联系电话', '请输入手机号', this.ownerPhone, (value: string) => {
              this.ownerPhone = value
            }, InputType.PhoneNumber)
            this.inputBlock('寄养开始时间', '例如 2026-04-21T10:00:00', this.fosterStartDate, (value: string) => {
              this.fosterStartDate = value
            })
            this.inputBlock('寄养结束时间', '例如 2026-04-25T18:00:00', this.fosterEndDate, (value: string) => {
              this.fosterEndDate = value
            })
            this.inputBlock('寄养单价', '默认 99 元/天', this.fosterPrice, (value: string) => {
              this.fosterPrice = value
            }, InputType.Number)
            this.inputBlock('寄养地址', '请输入托管或接送地址', this.fosterAddress, (value: string) => {
              this.fosterAddress = value
            })
            this.inputBlock('特殊要求', '如饮食、陪伴、药物提醒', this.specialRequirements, (value: string) => {
              this.specialRequirements = value
            })
            this.inputBlock('备注', '补充说明，可为空', this.remark, (value: string) => {
              this.remark = value
            })
          }
          .width('100%')
          .padding(18)
          .backgroundColor(Color.White)
          .borderRadius(20)

          Row() {
            Text(`${this.petTypeText}寄养服务`)
              .fontSize(13)
              .fontColor('#6B7280')
            Blank()
            Text(`¥${this.fosterPrice || '0'}/天`)
              .fontSize(20)
              .fontWeight(700)
              .fontColor('#E35D15')
          }
          .width('100%')
          .padding({ left: 4, right: 4 })

          Button(this.submitting ? '提交中...' : '提交寄养申请')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(600)
            .fontColor('#1A1A1A')
            .backgroundColor(CommonConstants.primaryColor)
            .borderRadius(24)
            .enabled(!this.submitting)
            .onClick(() => this.handleSubmit())
        }
        .width('100%')
        .padding({
          left: 16,
          right: 16,
          top: 16,
          bottom: 24
        })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
  }
}
