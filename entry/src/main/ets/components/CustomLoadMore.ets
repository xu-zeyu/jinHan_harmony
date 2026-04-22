import { WindowSizeWrapper } from "../utils/wrapper/windowSize"
import { AppStorageV2 } from "@kit.ArkUI"
import { CommonLoadMoreStatus } from "../interface/common";
import { CommonConstants } from "../constants";

@ComponentV2
export struct CustomLoadMore {
  @Local storage: WindowSizeWrapper = AppStorageV2.connect(WindowSizeWrapper)!;
  @Local bottomSafeHeight: number = this.storage.bottomRectHeight;
  @Param loadMore: CommonLoadMoreStatus = 'loading';
  getLoadMoreStatus = () => {
    switch (this.loadMore) {
      case 'loading':
        return '加载中...'
      case 'done':
        return '没有更多了~'
      default:
        return '上拉加载'
    }
  }

  build() {
    Column() {
      Row() {
        if (this.loadMore === 'loading') {
          Image($r('app.media.loadMoreLoading')).width(16).height(16).objectFit(ImageFit.Fill)
        } else {
          Text(this.getLoadMoreStatus()).fontSize(11).fontColor('#ccc').fontWeight(500)
        }
      }.width(CommonConstants.FULL_WIDTH).height(24).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)
    }
    .width(CommonConstants.FULL_WIDTH)
    .height(this.bottomSafeHeight + 24)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}