import { promptAction, router } from '@kit.ArkUI';
import { ampsAd,AMPSSplashAd,AMPSBuildSplashView } from 'biz.beizi.adn';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct SplashADSetPage {
  @State spaceId: string = '15288';
  @State hasSplash: boolean = false
  splashAd?: AMPSSplashAd
  option: ampsAd.AdOptions ={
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
    onRenderOk:()=>{
      //方式1
      let windowStage = (getContext() as common.UIAbilityContext).windowStage
      this.splashAd?.showAd({windowStage:windowStage})
      //方式2
      //this.hasSplash = true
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
      this.hasSplash = false
    }
  }
  aboutToAppear(): void {
    this.splashAd = new AMPSSplashAd(this.option, this.callback)
  }
  build() {
    Column(){
      if (this.hasSplash){
        AMPSBuildSplashView(this.splashAd, { windowStage: (getContext() as common.UIAbilityContext).windowStage })
      }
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
  onBackPress(): boolean | void {
    //显示开屏广告是拦截返回
    if (this.hasSplash) {
      return true
    }
    return false
  }
}
export interface  ParamModel{
  spaceId:string
}