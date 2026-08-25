import { router } from "@kit.ArkUI"

@Builder
export function SplashTopBarView(title: string | Resource) {
  // 顶部栏
  Row() {
    Button("返回")
      .fontColor(Color.Black)
      .fontSize(22)
      .align(Alignment.Start)
      .backgroundColor(Color.Transparent)
      .layoutWeight(1)
      .onClick(() => {
        router.back()
      })
    Text(title)
      .fontSize(24)
      .fontWeight(FontWeight.Bold)
      .textShadow({
        color: Color.Black,
        radius: 2,
        offsetY: 2,
        offsetX: 2
      })
      .align(Alignment.Center)
      .textAlign(TextAlign.Center)
    Flex().layoutWeight(1)
  }
  .width('100%')
  .height("60")
  .margin({ top: 50, bottom: 0 })
}