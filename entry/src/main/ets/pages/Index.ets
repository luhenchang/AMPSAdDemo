import { router } from '@kit.ArkUI';

@Entry
@Component
struct Index {

  build() {
    Column({ space: 20 }) {

      Button('开屏广告测试')
        .onClick(() => {
          console.log('button开屏广告测试跳转')
          router.pushUrl({
            url:'pages/SplashTestMainPage'
          })
        })

      Button('开屏组件广告测试')
        .onClick(() => {
          console.log('button开屏广告测试跳转')
          router.pushUrl({
            url:'pages/splash/AMPSBuildSplashViewPage'
          })
        })

      Button('S2S开屏广告测试')
        .onClick(() => {
          router.pushUrl({
            url:'pages/AdSplashS2SPage'
          })
        })

      Button('插屏广告测试')
        .onClick(() => {
          console.log('button插屏广告测试跳转')
          router.pushUrl({
            url:'pages/InterstitialPage'
          })
        })

      Button('原生广告测试')
        .onClick(() => {
          console.log('button原生广告测试跳转')
          router.pushUrl({
            url:'pages/NativeAdSet'
          })
        })

      Button('原生自选然测试页面').onClick(()=>{
        router.pushUrl({
          url: 'pages/NativeSelfRenderAdPage'
        })
      })

      Button('字符串校验工具')
        .onClick(() => {
          console.log('button字符串校验工具跳转')
          router.pushUrl({
            url: 'pages/StringValidatorPage'
          })
        })
    }

    .justifyContent(FlexAlign.Center)
    .height('100%')
    .width('100%')
  }
}

export interface  ParamModel{
  spaceId:string
}