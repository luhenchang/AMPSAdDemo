import { router } from '@kit.ArkUI';

@Entry
@Component
struct SplashADSetPage {
  @State spaceId: string = '15288';
  build() {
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

        Button('进入开屏广告测试页')
          .onClick(() => {
            router.pushUrl({
              url:'pages/AdSplashTestPage',
              params:{
                spaceId:this.spaceId
              }
            })
          })
      }
      .justifyContent(FlexAlign.Center)
      .layoutWeight(1)
      .width('100%')
    }
  }
}