import { ampsAd, AMPSInterstitialAd, AMPSBuildInterstitialView } from 'biz.beizi.adn';
import { promptAction, router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct InterstitialPage {
  @State spaceId: string = '111502';
  @State adShow: boolean = false
  callback: ampsAd.CallBack = {
    onLoadSuccess: (): void => {
    },
    onLoadFailure: (code: number, message: string): void => {
      //promptAction.showToast({ message: `${message}:code=${code}` })
    },
    onRenderOk: (): void => {
      //方法一：Stack中显示插屏广告
      //this.adShow = true
      //方法二：调用.showAd显示广告
      let windowStage = (getContext() as common.UIAbilityContext).windowStage
      this.interAd?.showAd({windowStage:windowStage,uiContext:this.getUIContext()})
    },
    onAdShow: (): void => {
    },
    onAdExposure: (): void => {
    },
    onAdClicked: (): void => {

    },
    onAdClosed: (): void => {
      this.adShow = false
      console.log('------onAdClosed------')
    }
  }
  interAd?: AMPSInterstitialAd

  requestInterAd() {
    this.interAd = new AMPSInterstitialAd({
      spaceId: this.spaceId
    }, this.callback)
    this.interAd.load()
  }
  build() {
    Stack(){
      Column(){
        Row(){
          Button("返回")
            .fontColor(Color.Black)
            .fontSize(22)
            .align(Alignment.BottomStart)
            .backgroundColor(Color.Transparent)
            .onClick(()=>{
              router.back()
            })
        }
        .alignItems(VerticalAlign.Bottom)
        .width('100%')
        .height("60")
        Column({ space: 10 }) {
          Row({space:5}){
            Text("spaceId:")
            TextInput({placeholder: '请输入spaceId',text:$$this.spaceId}).layoutWeight(1)
          }
          .width('80%')
          Button('插屏广告弹窗')
            .onClick(() => {
              this.requestInterAd()
            })

          Button('插屏广告-navigation弹窗')
            .onClick(() => {
              this.requestInterAd()
            })
        }
        .justifyContent(FlexAlign.Center)
        .layoutWeight(1)
        .width('100%')
      }
      if (this.adShow){
        AMPSBuildInterstitialView(this.interAd)
      }
    }
  }
}