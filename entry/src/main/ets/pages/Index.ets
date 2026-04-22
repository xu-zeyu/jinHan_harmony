import { WindowSizeWrapper } from '../utils';
import { AppStorageV2, router } from '@kit.ArkUI';
import { Home } from '../view';
import { CommonConstants } from '../constants';
import { My } from '../view/home/my';


@Entry
@ComponentV2
struct Index {
  @Local storage: WindowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper)!;
  @Local bottomRectHeight: number = this.storage.bottomRectHeight;

  // 当前 tabBar 激活 index
  @Local tabBarActiveIndex: number = 0;

  // tabBar item 构造器
  @Builder tabBarBuilder(index:number,text:string,icon:Resource,activeIcon:Resource){
    Column(){
      Image(this.tabBarActiveIndex === index ? activeIcon : icon).width(28).height(28).objectFit(ImageFit.Fill);
      Text(text).fontSize(10).fontColor(this.tabBarActiveIndex === index ? '#000000' :'#A0A0A0').fontWeight(500)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }

  //tabBar 切换事件

  handleTabChange = (index:number) => {
    this.tabBarActiveIndex = index
  }

  build() {
    Tabs({
      barPosition:BarPosition.End,
      index:$$this.tabBarActiveIndex,
    }){
      TabContent(){
        Home()
      }.tabBar(this.tabBarBuilder(0,'买只宠物',$r('app.media.tabBar_home'),$r('app.media.tabBar_home_active')))
      TabContent(){

      }.tabBar(this.tabBarBuilder(1,'商家',$r('app.media.tabBar_shop'),$r('app.media.tabBar_shop_active')))
      TabContent(){

      }.tabBar(this.tabBarBuilder(2,'消息',$r('app.media.tabBar_message'),$r('app.media.tabBar_message_active')))
      TabContent(){
        My()
      }.tabBar(this.tabBarBuilder(3,'我的',$r('app.media.tabBar_my'),$r('app.media.tabBar_my_active')))
    }
    .scrollable(false)
    .barHeight(46)
    .animationDuration(0)
    .padding({ bottom: this.bottomRectHeight })
    .onChange((index) => {
      this.tabBarActiveIndex = index
    })
  }
}
