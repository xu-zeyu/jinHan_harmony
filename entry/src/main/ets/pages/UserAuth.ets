import { promptAction, router } from '@kit.ArkUI'
import { CommonConstants } from '../constants'
import { CustomNavBar } from '../components'
import { commonStore } from '../utils'
import { StoreKey, StoreLoginType } from '../interface/store'
import { getUserInfo, submitUserAuth } from '../api'

@Entry
@ComponentV2
struct UserAuthPage {
  @Local realName: string = ''
  @Local idNumber: string = ''
  @Local gender: string = 'M'
  @Local validStartDate: string = ''
  @Local validEndDate: string = ''
  @Local userName: string = ''
  @Local userPhone: string = ''
  @Local userStatus: string = ''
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
    await this.loadUserInfo()
  }

  async loadUserInfo() {
    try {
      const response = await getUserInfo()
      if (response.code === '200' && response.data) {
        this.userName = response.data.username || ''
        this.userPhone = response.data.phone || ''
        this.userStatus = response.data.status || ''
      }
    } catch (error) {
      console.error('加载用户信息失败')
    }
  }

  getStatusText(): string {
    const statusTextMap: Record<string, string> = {
      "UNAUTHENTICATED": '未认证',
      "UNDER_REVIEW": '审核中',
      "COMPLETED": '已认证',
      "REJECTED": '已拒绝'
    }
    return statusTextMap[this.userStatus] || '未认证'
  }

  getStatusColor(): string {
    const colorMap: Record<string, string> = {
      "UNAUTHENTICATED": '#F59E0B',
      "UNDER_REVIEW": '#8B5CF6',
      "COMPLETED": '#10B981',
      "REJECTED": '#EF4444'
    }
    return colorMap[this.userStatus] || '#F59E0B'
  }

  getStatusBgColor(): string {
    const colorMap: Record<string, string> = {
      "UNAUTHENTICATED": '#FEF3C7',
      "UNDER_REVIEW": '#EEF2FF',
      "COMPLETED": '#D1FAE5',
      "REJECTED": '#FEE2E2'
    }
    return colorMap[this.userStatus] || '#FEF3C7'
  }

  isFormValid(): boolean {
    if (!this.realName.trim()) {
      promptAction.showToast({ message: '请输入真实姓名', duration: 1200, bottom: 120 })
      return false
    }
    if (!this.idNumber.trim() || this.idNumber.length < 15) {
      promptAction.showToast({ message: '请输入正确身份证号', duration: 1200, bottom: 120 })
      return false
    }
    if (!this.validStartDate.trim() || !this.validEndDate.trim()) {
      promptAction.showToast({ message: '请输入身份证有效期', duration: 1200, bottom: 120 })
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
      const response = await submitUserAuth({
        realName: this.realName,
        idNumber: this.idNumber,
        gender: this.gender,
        validStartDate: this.validStartDate,
        validEndDate: this.validEndDate
      })
      if (response.code === '200') {
        promptAction.showToast({ message: '认证资料已提交', duration: 1200, bottom: 120 })
        setTimeout(() => router.back(), 500)
      }
    } catch (error) {
      console.error('提交认证失败')
    } finally {
      this.submitting = false
    }
  }

  @Builder
  cardTitle(title: string, desc?: string) {
    Column({ space: 4 }) {
      Text(title).fontSize(17).fontWeight(600).fontColor('#1A1A1A')
      if (desc) {
        Text(desc).fontSize(12).fontColor('#8C8C8C').lineHeight(18)
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }

  @Builder
  inputBlock(label: string, placeholder: string, value: string, onChange: (value: string) => void,
    type: InputType = InputType.Normal) {
    Column({ space: 8 }) {
      Text(label).fontSize(13).fontWeight(500).fontColor('#4B5563')
      TextInput({ text: value, placeholder })
        .type(type)
        .fontSize(14)
        .fontColor('#1A1A1A')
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
  genderChip(label: string, value: string) {
    Text(label)
      .fontSize(14)
      .fontWeight(500)
      .fontColor(this.gender === value ? '#1A1A1A' : '#6B7280')
      .padding({
        left: 18,
        right: 18,
        top: 10,
        bottom: 10
      })
      .backgroundColor(this.gender === value ? '#F8D147' : '#F3F4F6')
      .borderRadius(22)
      .onClick(() => {
        this.gender = value
      })
  }

  @Builder
  authSuccessCard() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Column() {
          Text('✓')
            .fontSize(48)
            .fontColor('#10B981')
        }
        .width(96)
        .height(96)
        .backgroundColor('#D1FAE5')
        .borderRadius(48)
        .justifyContent(FlexAlign.Center)

        Text('认证成功')
          .fontSize(22)
          .fontWeight(700)
          .fontColor('#1A1A1A')

        Text('您的身份信息已通过审核，感谢您的信任。')
          .fontSize(14)
          .fontColor('#6B7280')
          .textAlign(TextAlign.Center)
          .maxLines(2)
      }
      .alignItems(HorizontalAlign.Center)

      Column({ space: 12 }) {
        Row() {
          Text('昵称').fontSize(13).fontColor('#6B7280')
          Blank()
          Text(this.userName || '未设置').fontSize(14).fontWeight(500).fontColor('#1A1A1A')
        }.width('100%')

        Row() {
          Text('手机号').fontSize(13).fontColor('#6B7280')
          Blank()
          Text(this.userPhone || '-').fontSize(14).fontWeight(500).fontColor('#1A1A1A')
        }.width('100%')

        Row() {
          Text('认证状态').fontSize(13).fontColor('#6B7280')
          Blank()
          Text(this.getStatusText())
            .fontSize(13)
            .fontWeight(600)
            .fontColor('#10B981')
            .padding({
              left: 10,
              right: 10,
              top: 6,
              bottom: 6
            })
            .backgroundColor('#D1FAE5')
            .borderRadius(16)
        }.width('100%')
      }
      .width('100%')

      Button('返回')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontWeight(600)
        .fontColor('#FFFFFF')
        .backgroundColor(CommonConstants.primaryColor)
        .borderRadius(24)
        .onClick(() => router.back())
    }
    .width('100%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }

  @Builder
  authReviewCard() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Column() {
          Text('⏳')
            .fontSize(48)
            .fontColor('#8B5CF6')
        }
        .width(96)
        .height(96)
        .backgroundColor('#EEF2FF')
        .borderRadius(48)
        .justifyContent(FlexAlign.Center)

        Text('审核中')
          .fontSize(22)
          .fontWeight(700)
          .fontColor('#1A1A1A')

        Text('我们正在审核您提交的资料，请耐心等待。')
          .fontSize(14)
          .fontColor('#6B7280')
          .textAlign(TextAlign.Center)
          .maxLines(2)
      }
      .alignItems(HorizontalAlign.Center)

      Button('返回')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontWeight(600)
        .fontColor('#FFFFFF')
        .backgroundColor(CommonConstants.primaryColor)
        .borderRadius(24)
        .onClick(() => router.back())
    }
    .width('100%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }

  @Builder
  authRejectedCard() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Column() {
          Text('✗')
            .fontSize(48)
            .fontColor('#EF4444')
        }
        .width(96)
        .height(96)
        .backgroundColor('#FEE2E2')
        .borderRadius(48)
        .justifyContent(FlexAlign.Center)

        Text('认证未通过')
          .fontSize(22)
          .fontWeight(700)
          .fontColor('#1A1A1A')

        Text('您提交的资料未通过审核，请检查信息后重新提交。')
          .fontSize(14)
          .fontColor('#6B7280')
          .textAlign(TextAlign.Center)
          .maxLines(2)
      }
      .alignItems(HorizontalAlign.Center)

      Button('重新提交')
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontWeight(600)
        .fontColor('#FFFFFF')
        .backgroundColor(CommonConstants.primaryColor)
        .borderRadius(24)
        .onClick(() => {
          this.userStatus = 'UNAUTHENTICATED'
        })
    }
    .width('100%')
    .padding(24)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }

  build() {
    Column() {
      CustomNavBar({
        title: '身份认证',
        isShowLeft: true
      })

      Scroll() {
        Column({ space: 16 }) {
          Column({ space: 14 }) {
            this.cardTitle('账号信息', '提交身份证资料后，我们会尽快完成审核。')
            Row() {
              Text('昵称').fontSize(13).fontColor('#6B7280')
              Blank()
              Text(this.userName || '未设置').fontSize(14).fontWeight(500).fontColor('#1A1A1A')
            }.width('100%')

            Row() {
              Text('手机号').fontSize(13).fontColor('#6B7280')
              Blank()
              Text(this.userPhone || '-').fontSize(14).fontWeight(500).fontColor('#1A1A1A')
            }.width('100%')

            Row() {
              Text('认证状态').fontSize(13).fontColor('#6B7280')
              Blank()
              Text(this.getStatusText())
                .fontSize(13)
                .fontWeight(600)
                .fontColor(this.getStatusColor())
                .padding({
                  left: 10,
                  right: 10,
                  top: 6,
                  bottom: 6
                })
                .backgroundColor(this.getStatusBgColor())
                .borderRadius(16)
            }.width('100%')
          }
          .width('100%')
          .padding(18)
          .backgroundColor(Color.White)
          .borderRadius(20)

          if (this.userStatus === 'COMPLETED') {
            this.authSuccessCard()
          } else if (this.userStatus === 'UNDER_REVIEW') {
            this.authReviewCard()
          } else if (this.userStatus === 'REJECTED') {
            this.authRejectedCard()
          } else {
            Column({ space: 16 }) {
              this.cardTitle('证件资料', '日期建议使用 YYYY-MM-DD 格式，例如 2026-04-21。')
              this.inputBlock('真实姓名', '请输入身份证姓名', this.realName, (value: string) => {
                this.realName = value
              })
              this.inputBlock('身份证号', '请输入身份证号码', this.idNumber, (value: string) => {
                this.idNumber = value
              })

              Column({ space: 8 }) {
                Text('性别').fontSize(13).fontWeight(500).fontColor('#4B5563')
                Row({ space: 10 }) {
                  this.genderChip('男', 'M')
                  this.genderChip('女', 'F')
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              this.inputBlock('有效期开始', '例如 2026-01-01', this.validStartDate, (value: string) => {
                this.validStartDate = value
              })
              this.inputBlock('有效期结束', '例如 2036-01-01', this.validEndDate, (value: string) => {
                this.validEndDate = value
              })

              Button(this.submitting ? '提交中...' : '提交认证')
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
            .padding(18)
            .backgroundColor(Color.White)
            .borderRadius(20)
          }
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
