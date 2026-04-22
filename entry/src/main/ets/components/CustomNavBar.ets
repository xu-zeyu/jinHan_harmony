import { AppStorageV2, router } from '@kit.ArkUI';
import { WindowSizeWrapper } from '../utils';

interface LinearGradientType {
  angle?: number | string,
  direction?: GradientDirection,
  colors: Array<[ResourceColor, number]>,
  repeating?: boolean
}

@ComponentV2
export struct CustomNavBar {
  // 顶部安全区
  @Local storage: WindowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper)!;
  @Local topSafeHeight: number = this.storage.topSafeHeight;
  // 监听 v1 是 watch
  @Monitor('storage.bottomRectHeight')
  onCountChange(mon: IMonitor) {
    this.topSafeHeight = this.storage.topSafeHeight;
  }

  @Param title: string | Resource = '';
  @BuilderParam NavBarRightRender?: () => void;
  @BuilderParam NavBarLeftRender?: () => void;
  @BuilderParam NavBarTitleRender?: () => void;
  @Param isSafeTop:boolean = true
  @Param isShowLeft: boolean = true;
  @Param backBgColor: string | Color = '#fff';
  @Param titleColor: string | Color = '#1A1A1A'
  @Param backColor: string | Color = '#1A1A1A'
  @Param opacityBg: number = 1;
  @Param isBackFn: boolean = false
  @Param linear:LinearGradientType | undefined = undefined

  @Event onBack: () => void = () => {
  };

  build() {
    Stack() {
      Row() {
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.backBgColor)
      .opacity(this.opacityBg)
      .linearGradient(this.linear ? this.linear : null)

      Column() {
        Row().height(this.isSafeTop ? this.topSafeHeight : 0)
        Row() {
          Column() {
            if (this.isShowLeft) {
              Row() {
                Image($r("app.media.back")).width(28).height(28).objectFit(ImageFit.Fill).fillColor(this.backColor)
              }
            }
            if (this.NavBarLeftRender) {
              this.NavBarLeftRender()
            }
          }
          .layoutWeight(3)
          .padding({ right: 12 })
          .alignItems(HorizontalAlign.Start)
          .onClick(() => {
            if (this.isBackFn) {
              this.onBack()
            } else {
              router.back()
            }
          })

          Column() {
            if (this.NavBarTitleRender){
              this.NavBarTitleRender()
            }else {
              Text(this.title)
                .fontColor(this.titleColor)
                .fontWeight(500)
                .textAlign(TextAlign.Center)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
          }.layoutWeight(4).justifyContent(FlexAlign.Start)

          Column() {
            if (this.NavBarRightRender) {
              this.NavBarRightRender()
            }
          }
          .layoutWeight(3)
          .padding({ right: 12 })
          .alignItems(HorizontalAlign.End)

        }
        .width('100%')
        .height(44)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height('100%')

    }.width('100%').height(this.isSafeTop ? this.topSafeHeight + 44 : 44)
  }
}