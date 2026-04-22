class JHanCountToController {
  /**
   * 开始滚动
   */
  start: () => void = () => {
  }
  /**
   * 暂停滚动
   */
  pause: () => void = () => {
  }
  /**
   * 重新开始滚动
   */
  reStart: () => void = () => {
  }
  /**
   * 重置滚动
   */
  reset: (time?: number) => void = () => {
  }
}

@ComponentV2
export struct JHanCountTo {
  /**
   * 开始值
   */
  @Param start: number = 0
  /**
   * 结束值
   */
  @Param end: number = 0
  /**
   * 持续时间，单位毫秒
   */
  @Param duration: number = 2000
  /**
   * 是否自动开始滚动
   */
  @Param autoPlay: boolean = true
  /**
   * 小数位数
   */
  @Param decimals: number = 0
  /**
   * 结尾使用缓动
   */
  @Param useEasing: boolean = true
  /**
   * 千位分隔符
   */
  @Param separator: ResourceStr = ''
  /**
   * 前置显示符号（如：¥、$、€等）
   */
  @Param prefix: ResourceStr = ''
  /**
   * 字体色
   */
  @Param color: ResourceColor = Color.Black
  /**
   * 字重
   */
  @Param fontWeight: FontWeight = FontWeight.Normal
  /**
   * 字号
   */
  @Param fontSize: Length = 14
  /**
   * 实例
   */
  @Param controller: JHanCountToController = new JHanCountToController()

  @Local formatVal: string = ''
  isCounting: boolean = false
  current: number = 0
  interval: number = 16
  timer: number = 0
  localStartVal: number = this.start
  localDuration: number = this.duration
  startTime: number = 0
  remaining: number = 0

  aboutToAppear(): void {
    this.controller.start = (): void => this.startCountDown()
    this.controller.pause = (): void => this.clearTimer()
    this.controller.reStart = (): void => this.reStart()
    this.controller.reset = (): void => this.reset()
    this.reset()
    this.autoPlay && this.startCountDown()
  }

  aboutToDisappear(): void {
    this.clearTimer()
  }

  // 开始滚动
  @Monitor("start, end")
  startCountDown() {
    this.startTime = 0
    this.localDuration = this.duration
    this.localStartVal = this.start
    this.isCounting = true
    this.countTo()
  }

  // 暂定状态，重新再开始滚动；或者滚动状态下，暂停
  reStart() {
    this.startTime = 0
    this.localDuration = this.remaining
    this.localStartVal = this.current
    this.countTo()
  }

  // 暂停滚动
  clearTimer() {
    clearTimeout(this.timer)
    this.timer = 0
  }

  // 重置滚动
  reset() {
    this.startTime = 0
    this.clearTimer()
    this.formatVal = this.formatWithPrefix(this.start)
  }

  // 新增帧率优化逻辑
  get optimalInterval() {
    const range = Math.abs(this.end - this.start);
    // 根据数值变化范围动态调整刷新频率
    return range > 1000 ? 32 : range > 100 ? 16 : 8;
  }

  // 滚动
  countTo() {
    this.clearTimer()
    this.timer = setTimeout(() => {
      if (this.isCounting) {
        let timestamp = Date.now() + this.interval
        if (!this.startTime) {
          this.startTime = timestamp
        }
        const progress = timestamp - this.startTime
        this.remaining = this.localDuration - progress

        if (this.useEasing) {
          this.current = this.easingFn(progress, this.localStartVal, this.end - this.localStartVal, this.localDuration)
        } else {
          this.current = this.localStartVal + (this.end - this.localStartVal) * (progress / this.localDuration)
        }

        // 修复：支持递减动画
        if (this.end < this.localStartVal) { // 递减场景
          this.current = Math.max(this.current, this.end) // 使用 Math.max 确保不低于结束值
        } else { // 递增场景
          this.current = Math.min(this.current, this.end) // 原有逻辑
        }

        // 新增：动画结束精确处理
        if (Math.abs(this.current - this.end) < Number.EPSILON) {
          this.current = this.end;
          this.clearTimer();
        }

        this.formatVal = this.formatWithPrefix(this.current)
        if (progress < this.localDuration) {
          this.countTo()
        }
      }
    }, this.optimalInterval)
  }

  // 缓动函数
  easingFn(t: number, b: number, c: number, d: number) {
    // 增加方向判断
    const direction = c >= 0 ? 1 : -1;
    const absC = Math.abs(c);

    // 支持双向的缓动计算
    return direction * (absC * (-Math.pow(2, (-10 * t) / d) + 1) * 1024) / 1023 + b;
  }

  // 格式化数字（不含前缀）
  private formatNumber(num: number): string {
    const arr = num.toFixed(this.decimals).split(".")
    let x1 = arr[0]
    const x2 = arr.length > 1 ? "." + arr[1] : ""
    const rgx = /(\d+)(\d{3})/
    if (this.separator) {
      while (rgx.test(x1)) {
        x1 = x1.replace(rgx, "$1" + this.separator + "$2")
      }
    }
    return x1 + x2
  }

  // 带前缀的格式化
  private formatWithPrefix(num: number): string {
    const formattedNumber = this.formatNumber(num)

    if (!this.prefix) {
      return formattedNumber
    }

    // 处理负数情况：前缀应该在负号后面
    if (num < 0) {
      const absoluteValue = Math.abs(num)
      const absoluteFormatted = this.formatNumber(absoluteValue)
      return `-${this.prefix}${absoluteFormatted}`
    }

    return `${this.prefix}${formattedNumber}`
  }

  build() {
    Text(this.formatVal)
      .fontColor(this.color)
      .fontSize(this.fontSize)
      .fontWeight(this.fontWeight)
  }
}