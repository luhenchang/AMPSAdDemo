//TODO 如果开发者希望底部有自己的图标和名称，一下是案例。默认如果不需要底部自定义内容，可忽略，
import { SplashWarnType } from "../data/ItemModel"

//这里需要注意，高度需要和config设置的splashAdBottomBuilderHeight保持一致
export const splashBottomHeightVP = 100 //（单位vp）
@Builder
export function SplashBottomVIew() {
  Row() {
    Image($r("app.media.asnp_ad_logo"))
      .width(50)
      .height(50)
      .margin({ right: 20 })
    Text("倍孜网络")
      .fontSize("20vp")
      .fontColor(Color.Black)
  }
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .backgroundColor(Color.White)
  .padding(20)
  .width('100%')
  .height(splashBottomHeightVP)
}

@Builder
export function WarmTopView(type:SplashWarnType){
  Row() {
    Text(getWarmBySplashWarmType(type))
      .layoutWeight(1)
      .fontColor(Color.Gray)
      .backgroundColor('#11414141')
      .padding(10)
  }.width('100%')
}

function getWarmBySplashWarmType(type:SplashWarnType) {
  switch (type){
    case SplashWarnType.SDK:
      return $r('app.string.sdk_no_bottom_warm')
    case SplashWarnType.SDK_BOTTOM:
      return $r('app.string.sdk_bottom_warm')
    case SplashWarnType.CUSTOM:
      return $r('app.string.custom_no_bottom_warm')
    case SplashWarnType.CUSTOM_BOTTOM:
      return $r('app.string.custom_bottom_warm')
  }

}
