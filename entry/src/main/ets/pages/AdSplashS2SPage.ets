import { ampsAd, AMPSAdSdk, AMPSBuildSplashView, AMPSSplashAd } from 'biz.beizi.adn';
import { promptAction, router } from '@kit.ArkUI';
import { S2SHttpUtil } from '../viewmodel/S2SHttpUtil';
import { common } from '@kit.AbilityKit';


const TAG: string = "AdTestPage"
const splashBottomHeightVP = 100

@Entry
@Component
struct AdSplashPage {
  @State hasBottomView: boolean = true;
  @State isLoading: boolean = false
  @State hasSplash: boolean = false
  option: ampsAd.AdOptions = {
    spaceId: '15288'
  }
  callback: ampsAd.CallBack = {
    onLoadSuccess: (): void => {
      this.isLoading = false
    },
    onLoadFailure: (code: number, message: string): void => {
      //promptAction.showToast({ message: message })
      this.isLoading = false
    },
    onRenderOk: (): void => {
      //this.hasSplash = true
      this.splashAd?.showAd({ windowStage: (this.getUIContext().getHostContext() as common.UIAbilityContext).windowStage })
    },
    onAdClicked: (): void => {

    },
    onAdClosed: (): void => {
      this.hasSplash = false
    }

  }
  splashAd?: AMPSSplashAd

  aboutToAppear(): void {
    if (this.hasBottomView) {
      this.option.splashAdBottomBuilderHeight = splashBottomHeightVP
    }
    //1、第一步获取bidToken
    AMPSAdSdk.getBidingManager()?.getBidToken(this.option.spaceId).then(async (bidToken) => {
      //2、第二步拿着bidToken和服务器去交互
      let s2sImpAdInfoModel = await S2SHttpUtil.getImpAdInfoByHttp({
        bidToken:bidToken,
        spaceId:this.option.spaceId,
        mAdType:"1",
        cpmBidFloor:"100"
      })
      //3、拿到服务端返回respToken设置给option.impAdInfo
      this.option.s2sImpl = s2sImpAdInfoModel?.respToken
      this.splashAd = new AMPSSplashAd(this.option, this.callback)
      this.splashAd.load()
    })
  }

  build() {
    Column() {
      Stack() {
        if (this.hasSplash && this.splashAd) {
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

      Column() {
        if (this.isLoading) {
          Text("广告加载中。。。")
        } else {
          Button("加载开屏广告")
            .onClick(() => {
              this.isLoading = true
              //1、第一步获取bidToken
              AMPSAdSdk.getBidingManager()?.getBidToken(this.option.spaceId).then(async (bidToken) => {
                //2、第二步拿着bidToken和服务器去交互
                let s2sImpAdInfoModel = await S2SHttpUtil.getImpAdInfoByHttp({
                  bidToken:bidToken,
                  spaceId:this.option.spaceId,
                  mAdType:"1",
                  cpmBidFloor:"100"
                })
                //3、拿到服务端返回respToken设置给option.impAdInfo
                this.option.s2sImpl = s2sImpAdInfoModel?.respToken
                this.splashAd = new AMPSSplashAd(this.option, this.callback)
                this.splashAd.load()
              })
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
