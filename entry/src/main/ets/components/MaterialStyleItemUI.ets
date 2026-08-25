import { ItemModel, SplashShowType } from "../data/ItemModel";
import { router } from "@kit.ArkUI";

export function textShadow(): ShadowOptions {
  return {
    color: Color.Black,
    radius: 5,
    offsetY: 2,
    offsetX: 2
  }
}

@Component
export struct MaterialStyleItemUI {
  @Prop item: ItemModel
  @Prop spaceId: string

  build() {
    Button() {
      Column() {
        Text(this.item.title)
          .fontColor('#ffffffff')
          .fontSize(20)
          .textShadow(textShadow())
          .width('100%')
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 8 });
        Row() {
          Text($r('app.string.type_string'))
            .fontSize(16)
            .fontColor('#ffffffff')
            .textShadow(textShadow())

          Text(this.getTypeName(this.item.type))
            .fontSize(16)
            .fontColor('#ffecebeb')
            .textShadow(textShadow())

          Image(this.getTypeIcon(this.item.type))
            .size({ width: 22, height: 22 }).fillColor(Color.White)
        }.margin({ bottom: 8 });

        Text(this.item.sub)
          .fontSize(16)
          .width('100%')
          .fontColor('#ffecebeb');

      }.justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Start).padding(16)
    }
    .id(this.item.itemId)
    .type(ButtonType.Normal)
    .onClick(() => {
      router.pushUrl({
        url: this.item.targetPage,
        params: { spaceId: this.spaceId }
      })
    })
    .backgroundColor('#007DFE')
    .width('90%')
    .margin({ left: 20, right: 20, top: 20 })
    .height(110)
    .borderRadius(12)
    .shadow({
      color: '#007DFE',
      radius: 12,
      offsetY: 6,
      offsetX: 3
    });
  }

  getTypeName(type: SplashShowType): string | Resource | string {
    switch (type) {
      case SplashShowType.SDK:
        return $r('app.string.splash_show_by_sdk')
      case SplashShowType.CUSTOM:
        return $r('app.string.splash_show_by_custom')
    }
  }

  getTypeIcon(type: SplashShowType): Resource {
    switch (type) {
      case SplashShowType.SDK:
        return $r('app.media.sdk_icon')
      case SplashShowType.CUSTOM:
        return $r('app.media.custom_icon')
    }
  }
}
