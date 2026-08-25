import { AMPSNativeAdListener, AMPSBuildNativeView, ampsAd, AMPSNativeAd, AMPSNativeAdWrapper } from 'biz.beizi.adn';
import { AMPSNativeInteractiveListener, AMPSNativeRenderListener } from 'biz.beizi.adn';

import { display, promptAction, router } from '@kit.ArkUI';
import { ParamModel } from './AdSplashTestPage';
import nativeViewModel from '../viewmodel/NativeAdViewModel';
import { AdItem, Item } from '../model/Item';


@Entry
@Component
struct NativeAdPage {
  @State adItems: Item[] = []
  @State listHeight: number = 120
  @State heightMap: Map<string, number> = new Map()
  private mRenderCallback: AMPSNativeRenderListener = {
    renderSuccess: (adWrapper: AMPSNativeAdWrapper) => {
      adWrapper.interactCallBack = this.mInterCallback
      this.heightMap.set(adWrapper.adId, 202)
      setTimeout(() => {
        let ad = new AdItem(adWrapper)
        nativeViewModel.addData(2, ad)
      }, 10)
    },
    renderFailed: (adWrapper: AMPSNativeAdWrapper) => {
      console.log("onAdShown:" + adWrapper.adId)
    }
  }
  private mInterCallback: AMPSNativeInteractiveListener = {
    onAdClicked: (adId?: string): void => {
      console.log("客户端onAdClicked:" + adId);
    },
    toCloseAd: (adId?: string): void => {
      nativeViewModel.deleteDataByAdId(adId);
    },
    onAdShow: (adId?: string | undefined): void => {
      console.log("onAdShown:" + adId)
    },
    onAdExposure: (adId?: string | undefined): void => {
      console.log("onAdExposure" + adId)
    }
  }
  private callback: AMPSNativeAdListener = {
    loadOk: (adItems: AMPSNativeAdWrapper[]): void => {
      for (let adItemsElement of adItems) {
        adItemsElement.renderCallBack = this.mRenderCallback
        //adItemsElement.option.mExpressSize = [300,400]
        adItemsElement.renderAd()
      }
    },
    loadFail: (code: number, message: string): void => {
      //promptAction.showToast({ message: `${message}:code=${code}` })
    }
  }
  itemPaddingLeft: number = 10
  itemPaddingRight: number = 10

  aboutToAppear(): void {
    let option: ampsAd.AdOptions = {
      spaceId: '15295',
      adCount: 3,//这里建议一个。
      //TODO 这里需要注意，如果Item宽度设置了padding，广告需要和其他Item展示一致，这里减去left+right；高度，建议200，当然看你们设计需要可以设置和其他Item一致。
      expressSize: [px2vp(display.getDefaultDisplaySync().width) - (this.itemPaddingLeft + this.itemPaddingRight), 200]
    }
    let map: ParamModel = router.getParams() as ParamModel
    option.spaceId = map.spaceId
    //SDK外部调用加载广告
    new AMPSNativeAd(this.getUIContext(), option, this.callback)
      .load()
  }

  build() {
    Column() {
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

      List() {
        LazyForEach(nativeViewModel.getDataList(), (item: Item) => {
          ListItem() {
            Column() {
              if (item instanceof AdItem) {
                Column() {
                  AMPSBuildNativeView((item as AdItem).wrapper)
                }
              } else {
                Text(`第${item.index + 1}条=${item.message}`)
                  .height("120")
                  .width("100%")
                  .backgroundColor(Color.Blue)
                  .margin(10)
                  .textAlign(TextAlign.Center)
              }
            }
          }
        })
      }.padding({ left: this.itemPaddingLeft, right: this.itemPaddingRight })
      .width('100%')
      .height("100%")
    }
    .width('100%')
    .height("100%")

  }
}