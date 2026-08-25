import { promptAction, router } from '@kit.ArkUI';
import { ampsAd, AMPSSplashAd, AMPSBuildSplashView } from 'biz.beizi.adn';
import { splashBottomHeightVP, WarmTopView } from '../../components/SplashBottomView';
import { SplashTopBarView } from '../../components/SplashTopBarView';
import { SplashWarnType } from '../../data/ItemModel';
import { common } from '@kit.AbilityKit';

/**
 * ⭐⭐⭐⭐注意：SplashBottomView高度需要和option.splashAdBottomBuilderHeight一致
 * 1、showSlash(wrapBuilder(SplashBottomVIew))
 * 2、option.splashAdBottomBuilderHeight = splashBottomHeightVP
 */

@Builder
function SplashBottomVIew() {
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

@Entry
@Component
struct SplashAdBySDKShowCmBottomTestPage {
  splashAd?: AMPSSplashAd
  option: ampsAd.AdOptions = {
    spaceId: '15288',
    adCount: 1,
    timeoutInterval: 12000
  }
  callback: ampsAd.CallBack = {
    onLoadSuccess: (): void => {
    },
    onLoadFailure: (code: number, message: string): void => {
      //promptAction.showToast({ message: `${message}:code=${code}` })
    },
    onRenderOk: () => {
      //TODO 调用SDK即可,需要注意自定义底部内容：需要底部容器Builder的高度需要和option.splashAdBottomBuilderHeight一致
      let windowStage = (getContext() as common.UIAbilityContext).windowStage
      this.splashAd?.showAd({windowStage:windowStage,bottomWrappedBuilder:wrapBuilder(SplashBottomVIew)})
    },
    onAdShow: (): void => {
      console.log('onAdShown')
    },
    onAdExposure: (): void => {
      console.log('onAdExposure')
    },
    onAdClicked: (): void => {
      console.log('onAdClicked')
    },
    onAdClosed: (): void => {
      console.log('onAdClosed')
    }
  }

  aboutToAppear(): void {
    let routerOption = router.getParams() as Record<string, string>
    if (routerOption) {
      this.option.spaceId = routerOption['spaceId']
    }
    //TODO 别忘记
    this.option.splashAdBottomBuilderHeight = splashBottomHeightVP
    this.splashAd = new AMPSSplashAd(this.option, this.callback)
    //TODO 一般会在aboutToAppear()中自动加载广告。当然建议开屏页面在EntryAbility内部初始化。可参照EntryAbility进行配置。
    this.splashAd?.load()
  }

  build() {
    Column() {
      SplashTopBarView($r('app.string.splash_ad'))
      WarmTopView(SplashWarnType.SDK_BOTTOM)


      Column({ space: 10 }) {
        Text("自己页面内容")
          .fontSize(18)
          .fontColor(Color.Red)
          .fontWeight(FontWeight.Normal)
          .textShadow({
            color: Color.Black,
            radius: 2,
            offsetY: 2,
            offsetX: 2
          })
          .margin({ top: 50, bottom: 20 })
        Button('加载开屏广告')
          .onClick(() => {
            this.splashAd?.load()
          })
      }
      .justifyContent(FlexAlign.Center)
      .layoutWeight(1)
      .width('100%')

    }
  }
}