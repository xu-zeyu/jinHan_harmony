import dayjs from 'dayjs'
import { CustomRefreshImp } from '../imp/Refresh';

@ComponentV2
export struct CustomRefresh {
  @BuilderParam ContentRender: () => void
  @Require @Param refreshConstructor:CustomRefreshImp;
  @Event onRefresh:  () =>  Promise<void> = async () => {
  }

  // 动态生成文本
  getStatusText() {
    switch (this.refreshConstructor.refreshStatus) {
      case RefreshStatus.Inactive:
        return "下拉刷新"
      case RefreshStatus.Drag:
        return "下拉刷新"
      case RefreshStatus.OverDrag:
        return "松手加载"
      case RefreshStatus.Refresh:
        if (this.refreshConstructor.loadingComplete){
          return "加载完成"
        }
        return "努力加载中 ..."
      case RefreshStatus.Done:
        return "加载完成"
    }
    return "下拉刷新"
  }

  @Builder
  getRefreshDisPlay() {
      Column({space: 4}) {
        if (this.refreshConstructor.refreshStatus === RefreshStatus.Refresh) {
          if (this.refreshConstructor.loadingComplete) {
            Image($r("app.media.refresh")).width(32).height(32).objectFit(ImageFit.Fill).fillColor('#1A1A1A')
          }else{
            Image($r("app.media.refreshGif")).width(32).height(32).objectFit(ImageFit.Fill).fillColor('#1A1A1A')
          }
        } else {
          Image($r("app.media.refresh"))
            .width(32)
            .height(32)
            .objectFit(ImageFit.Fill)
            .fillColor('#1A1A1A')
            .animation({ duration: 300 })
        }

        Text(this.getStatusText())
          .fontColor('#999')
          .fontSize(10)
      }
      .height('100%')
      .height(46)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
  }

  build() {
    Refresh({ refreshing: $$this.refreshConstructor.isRefreshing, builder: this.getRefreshDisPlay() }) {
      // 渲染内容
      this.ContentRender()
    }
    .refreshOffset(50)
    .onStateChange(async (state) => {
      this.refreshConstructor.refreshStatus = state
    })
    .pullDownRatio(this.refreshConstructor.isRefreshing ? 0 : 0.35)
    .pullToRefresh(true)
    .onRefreshing(async () => {
      this.refreshConstructor.loadingComplete = false;
      this.refreshConstructor.time = dayjs(new Date()).format('HH:mm')
      let  res =  await new Promise<boolean>(async (resolve, reject)=>{
        // 松手加载
        try {
          await new Promise<boolean>(async (resolve)=>{
            await this.onRefresh()
            setTimeout(()=>{
              this.refreshConstructor.loadingComplete = true // 加载完成
              resolve(true)
            },400)
          })
          setTimeout(()=>{
            resolve(true)
          },600)
        }catch {
          resolve(true)
        }
      })
      if (res) {
        this.refreshConstructor.updateRefresh()
      }
    })
    .layoutWeight(1)
  }
}