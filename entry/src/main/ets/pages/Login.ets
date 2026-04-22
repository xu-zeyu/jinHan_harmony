import { router } from '@kit.ArkUI'
import { smsLogin, sendSmsCode } from '../api'
import { StoreKey, StoreLoginType } from '../interface/store'
import { commonStore } from '../utils'
import { RouterConfig } from '../utils/routerConfig'
import { CommonConstants } from '../constants'
import { JSON } from '@kit.ArkTS'

@Entry
@ComponentV2
struct LoginPage {
  @Local phone: string = ''
  @Local smsCode: string = ''
  @Local password: string = ''
  @Local countdown: number = 0
  @Local isSending: boolean = false
  @Local isLoggingIn: boolean = false
  @Local errorMsg: string = ''
  @Local showPassword: boolean = false
  private timer: number | null = null

  isPhoneValid(): boolean {
    return /^1[3-9]\d{9}$/.test(this.phone)
  }

  isFormValid(): boolean {
    if (!this.isPhoneValid()) {
      this.errorMsg = '请输入正确的手机号'
      return false
    }
    if (!this.smsCode || this.smsCode.length !== 6) {
      this.errorMsg = '请输入6位验证码'
      return false
    }
    if (!this.password || this.password.length < 6) {
      this.errorMsg = '密码长度不能少于6位'
      return false
    }
    this.errorMsg = ''
    return true
  }

  async handleSendSms() {
    if (this.isSending || this.countdown > 0) return
    if (!this.isPhoneValid()) {
      this.errorMsg = '请输入正确的手机号'
      return
    }
    this.isSending = true
    this.errorMsg = ''
    try {
      const response = await sendSmsCode(this.phone)
      if (response.code === '200') {
        this.startCountdown()
        this.errorMsg = '验证码已发送'
      } else {
        this.errorMsg = response.msg || '发送失败'
      }
    } catch (error) {
      this.errorMsg = '发送失败，请重试'
    } finally {
      this.isSending = false
    }
  }

  startCountdown() {
    this.countdown = 60
    this.timer = setInterval(() => {
      this.countdown--
      if (this.countdown <= 0) this.clearTimer()
    }, 1000)
  }

  clearTimer() {
    if (this.timer) {
      clearInterval(this.timer)
      this.timer = null
    }
    this.countdown = 0
  }

  async handleLogin() {
    if (!this.isFormValid()) return
    this.isLoggingIn = true
    this.errorMsg = ''
    try {
      const response = await smsLogin({
        phone: this.phone,
        smsCode: this.smsCode,
        password: this.password
      })
      if (response.code === '200' && response.data) {
        await commonStore<StoreLoginType>(StoreKey.loginStore).setStore({ accessToken: response.data })
        router.back()
      } else {
        this.errorMsg = response.msg || '登录失败'
      }
    } catch (error) {
      this.errorMsg = error.response?.data?.msg || '登录失败，请重试'
    } finally {
      this.isLoggingIn = false
    }
  }

  aboutToDisappear(): void {
    this.clearTimer()
  }

  build() {
    Column() {
      // 顶部黄色区域
      Column() {
        Column({ space: 8 }) {
          Image($r("app.media.app_icon"))
            .width(72)
            .height(72)
            .borderRadius(20)
            .shadow({ radius: 16, color: 'rgba(0,0,0,0.12)', offsetX: 0, offsetY: 6 })

          Text('金汉宠物')
            .fontSize(26)
            .fontWeight(800)
            .fontColor('#1A1A1A')

          Text('发现你的完美萌宠伙伴')
            .fontSize(14)
            .fontColor('#5A5A5A')
        }
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 60, bottom: 40 })
      }
      .width('100%')
      .backgroundColor(CommonConstants.primaryColor)

      // 表单区域（白色圆角卡片）
      Column({ space: 16 }) {
        // 手机号
        Column({ space: 6 }) {
          Text('手机号').fontSize(13).fontWeight(500).fontColor('#374151')
          Row() {
            Text('+86')
              .fontSize(14)
              .fontColor('#374151')
              .padding({ left: 14, right: 10 })

            Column()
              .width(1)
              .height(16)
              .backgroundColor('#E5E7EB')

            TextInput({ placeholder: '请输入手机号', text: $$this.phone })
              .placeholderColor('#9CA3AF')
              .placeholderFont({ size: 14 })
              .fontSize(14)
              .fontColor('#111827')
              .backgroundColor(Color.Transparent)
              .maxLength(11)
              .layoutWeight(1)
              .type(InputType.PhoneNumber)
              .padding({ left: 10, right: 14, top: 0, bottom: 0 })
          }
          .width('100%')
          .height(48)
          .backgroundColor('#F9FAFB')
          .borderRadius(12)
          .border({ width: 1, color: '#E5E7EB' })
          .alignItems(VerticalAlign.Center)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // 密码
        Column({ space: 6 }) {
          Text('密码').fontSize(13).fontWeight(500).fontColor('#374151')
          Row() {
            TextInput({ placeholder: '请输入密码', text: $$this.password })
              .placeholderColor('#9CA3AF')
              .placeholderFont({ size: 14 })
              .fontSize(14)
              .fontColor('#111827')
              .backgroundColor(Color.Transparent)
              .maxLength(20)
              .layoutWeight(1)
              .type(this.showPassword ? InputType.Normal : InputType.Password)
              .padding({ left: 14, right: 0, top: 0, bottom: 0 })

            Text(this.showPassword ? '隐藏' : '显示')
              .fontSize(12)
              .fontColor('#6B7280')
              .padding({ left: 8, right: 14 })
              .onClick(() => { this.showPassword = !this.showPassword })
          }
          .width('100%')
          .height(48)
          .backgroundColor('#F9FAFB')
          .borderRadius(12)
          .border({ width: 1, color: '#E5E7EB' })
          .alignItems(VerticalAlign.Center)
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // 验证码
        Column({ space: 6 }) {
          Text('验证码').fontSize(13).fontWeight(500).fontColor('#374151')
          Row({ space: 10 }) {
            TextInput({ placeholder: '请输入6位验证码', text: $$this.smsCode })
              .placeholderColor('#9CA3AF')
              .placeholderFont({ size: 14 })
              .fontSize(14)
              .fontColor('#111827')
              .backgroundColor('#F9FAFB')
              .maxLength(6)
              .layoutWeight(1)
              .height(48)
              .type(InputType.Number)
              .borderRadius(12)
              .border({ width: 1, color: '#E5E7EB' })
              .padding({ left: 14, right: 14 })

            Text(this.countdown > 0 ? `${this.countdown}s` : (this.isSending ? '发送中' : '获取验证码'))
              .fontSize(13)
              .fontWeight(600)
              .fontColor(this.countdown > 0 ? '#9CA3AF' : '#1A1A1A')
              .height(48)
              .padding({ left: 16, right: 16 })
              .backgroundColor(this.countdown > 0 ? '#F3F4F6' : CommonConstants.primaryColor)
              .borderRadius(12)
              .onClick(() => { this.handleSendSms() })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')

        // 错误提示
        if (this.errorMsg) {
          Text(this.errorMsg)
            .fontSize(13)
            .fontColor(this.errorMsg === '验证码已发送' ? '#10B981' : '#EF4444')
            .width('100%')
        }

        // 登录按钮
        Button(this.isLoggingIn ? '登录中...' : '立即登录')
          .width('100%')
          .height(50)
          .fontSize(16)
          .fontWeight(700)
          .fontColor('#1A1A1A')
          .backgroundColor(CommonConstants.primaryColor)
          .borderRadius(14)
          .enabled(!this.isLoggingIn)
          .shadow({ radius: 8, color: 'rgba(248,209,71,0.4)', offsetX: 0, offsetY: 4 })
          .onClick(() => { this.handleLogin() })
          .margin({ top: 4 })
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 28, bottom: 24 })
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 24, topRight: 24 })
      .margin({ top: -20 })

      // 底部协议
      Row({ space: 4 }) {
        Text('登录即表示同意')
          .fontSize(12)
          .fontColor('#9CA3AF')

        Text('《用户协议》')
          .fontSize(12)
          .fontColor('#374151')
          .fontWeight(500)

        Text('和')
          .fontSize(12)
          .fontColor('#9CA3AF')

        Text('《隐私政策》')
          .fontSize(12)
          .fontColor('#374151')
          .fontWeight(500)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 16 })
      .backgroundColor(Color.White)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
