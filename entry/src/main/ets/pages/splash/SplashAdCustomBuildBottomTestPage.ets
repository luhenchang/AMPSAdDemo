import { promptAction, router } from '@kit.ArkUI';
import { ampsAd, AMPSSplashAd, AMPSBuildSplashView } from 'biz.beizi.adn';
import { splashBottomHeightVP, SplashBottomVIew, WarmTopView } from '../../components/SplashBottomView';
import { SplashTopBarView } from '../../components/SplashTopBarView';
import { SplashWarnType } from '../../data/ItemModel';
import { common } from '@kit.AbilityKit';

/**
 * ⭐⭐⭐⭐注意：SplashBottomView高度需要和option.splashAdBottomBuilderHeight一致
 * 1、自己定义底部内容以及底部高度
 * 2、option.splashAdBottomBuilderHeight = splashBottomHeightVP【需要和底部高度一致】
 * 3、需要自己结合开屏页面状态处理onBackPress
 */
@Entry
@Component
struct SplashAdCustomBuildBottomTestPage {
  @State hasSplash: boolean = false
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
      //TODO 测量摆放约束计算成功，可去显示了
      this.hasSplash = true
    },
    onAdShow: (): void => {
      console.log('onAdShown')
    },
    onAdExposure: (): void => {
      console.log('onAdExposure')
    },
    onAdClicked: (): void => {
      console.log('onAdClicked')
      this.hasSplash = false
    },
    onAdClosed: (): void => {
      console.log('onAdClosed')
      this.hasSplash = false
    }
  }

  aboutToAppear(): void {
    let routerOption = router.getParams() as Record<string, string>
    if (routerOption) {
      this.option.spaceId = routerOption['spaceId']
    }
    //TODO 别忘记底部自定义高度需要这里设置，保证测量正确
    this.option.splashAdBottomBuilderHeight = splashBottomHeightVP
    this.splashAd = new AMPSSplashAd(this.option, this.callback)
    //TODO 一般会在aboutToAppear()中自动加载广告。当然建议开屏页面在EntryAbility内部初始化。可参照EntryAbility进行配置。
    this.splashAd?.load()
  }

  build() {
    Column() {
      Stack() {
        //TODO 通过状态控制开屏控件页面内容的显示与否
        if (this.hasSplash) {
          Column() {
            Stack() {
              AMPSBuildSplashView(this.splashAd, { windowStage: (getContext() as common.UIAbilityContext).windowStage })
            }
            .flexGrow(1)
            .width('100%')
            .height(100)
            //TODO 自己写相关设计即可
            //wrapBuilder(SplashBottomVIew).builder()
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
          .width("100%")
          .height("100%")
        }
      }

      SplashTopBarView($r('app.string.splash_ad'))
      WarmTopView(SplashWarnType.CUSTOM_BOTTOM)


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
  //TODO 开发者需要屏蔽开屏页面显示时不可被【侧滑、底部导航栏返回键】等影响，从而导致广告曝光所受影响。
  /**
   *
   * @returns
   */
  onBackPress(): boolean | void {
    //显示开屏广告是拦截返回
    if (this.hasSplash) {
      return true
    }
    return false
  }
}