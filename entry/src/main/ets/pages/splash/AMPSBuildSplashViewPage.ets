import { ampsAd, AMPSBuildSplashView, AMPSSplashAd } from 'biz.beizi.adn';
import { promptAction, router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';

const TAG: string = "AdSplashPage"
const splashBottomHeightVP = 100
@Entry
@Component
struct AMPSBuildSplashViewPage {
  @State hasBottomView: boolean = true;
  @State isLoading: boolean = false
  @State hasSplash: boolean = false
  option: ampsAd.AdOptions = {
    spaceId: '15288'
  }
  callback: ampsAd.CallBack = {
    onLoadSuccess: (): void => {
      console.log("AdSplashPage-onLoadSuccess", TAG)
      this.isLoading = false
    },
    onLoadFailure: (code: number, message: string): void => {
      console.log("AdSplashPage-onLoadFailure" + code + ",msg:" + message, TAG)
      //promptAction.showToast({message:message})
      this.isLoading = false
    },
    onRenderOk: (): void => {
      console.log("AdSplashPage-onRenderOk", TAG)
      this.hasSplash = true
    },
    onAdShow: (): void => {
      hilog.info(0x0000, '广告加载显示完成 time=', '%{public}d',Date.now() );
      console.log("AdSplashPage-onAdShow", TAG)
    },
    onAdExposure: (): void => {
      console.log("AdSplashPage-onAdExposure", TAG)
    },
    onAdClicked: (): void => {
      console.log("AdSplashPage-onAdClicked", TAG)
      this.hasSplash = false
    },
    onAdClosed: (): void => {
      console.log("AdSplashPage-onAdClosed", TAG)
      this.hasSplash = false
    }

  }
  splashAd?: AMPSSplashAd

  arr :number[]= []
  onBackPress(): boolean | void {
    //显示广告期间，不让其跳转
    return this.hasSplash
  }
  async aboutToAppear(): Promise<void> {
  }

  build() {
    Column() {
      Stack(){
        if (this.hasSplash){
          Column() {
            Stack() {
              AMPSBuildSplashView(this.splashAd, { windowStage: (getContext() as common.UIAbilityContext).windowStage })
            }
            .flexGrow(1)
            .width('100%')
            .height(this.hasBottomView ? 100 : "100%")
            if (this.hasBottomView) {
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
          }
          .width("100%")
          .height("100%")
        }
      }
      Row() {
        Button("返回")
          .fontColor(Color.Black)
          .fontSize(22)
          .align(Alignment.BottomStart)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            router.back()
          })
      }
      .alignItems(VerticalAlign.Bottom)
      .width('100%')
      .height("60")
      Column({space:5}) {
        if (this.isLoading) {
          Text("广告加载中。。。")
        } else {
          Button("加载开屏广告")
            .onClick(() => {
              hilog.info(0x0000, '广告加载显示开始 time=', '%{public}d',Date.now() );
              this.isLoading = true
              if (this.splashAd) {
                this.splashAd.load()
                return
              }
              this.splashAd = new AMPSSplashAd(this.option, this.callback,this.getUIContext())
              this.splashAd?.load()
            })
        }
      }
      .justifyContent(FlexAlign.Center)
      .width('100%')
      .height('100%')
      .backgroundColor(Color.White)

    }
  }
}
