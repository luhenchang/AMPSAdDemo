import {
  AMPSAdItemClickType,
  ampsAd,
  AMPSAdVideoPlayConfigBuilder,
  AMPSArrayList,
  AMPSMaterialType,
  AMPSNativeAd,
  AMPSNativeAdListener,
  AMPSNativeAdWrapper,
  AMPSNativeContainer,
  AMPSNativeInteractiveListener,
  AMPSVideoAutoPlayType,
  AMPSNativeRenderListener
} from 'biz.beizi.adn';

import { promptAction } from '@kit.ArkUI';
import { util } from '@kit.ArkTS';
import { AMPSBuildNativeAdVideoView } from 'biz.beizi.adn';
import { common } from '@kit.AbilityKit';
import { AdItem, Item } from '../model/Item';


const TAG: string = "NativeAdPage"

@Entry
@Component
struct NativeAdPage {
  private clickIds = new AMPSArrayList<string>();
  private rootComponentId: string = util.generateRandomUUID();
  @State message: string = 'Hello World';
  arr: string[] = ["aaaaaaaaaaa", "bbbbbbbbb", "ccccccccc",
    "dddddddd", "eeeeeeeee", "aaaaaaaaaaa111", "bbbbbbbbb222", "ccccccccc333",
    "dddddddd444", "eeeeeeeee555"]
  @State adItems: Item[] = []
  @State listHeight: number = 120
  @State heightMap: Map<string, number> = new Map()
  mInterCallback: AMPSNativeInteractiveListener = {
    onAdClicked: (adId?: string): void => {
      console.log("客户端onAdClicked");
    },
    toCloseAd: (bidId?: string): void => {
      let index = -1;
      for (let i = 0; i < this.adItems.length; i++) {
        if (!(this.adItems[i] instanceof AdItem)) {
          continue;
        }
        let ad = this.adItems[i] as AdItem;
        if (ad.wrapper.adId == bidId) {
          index = i;
        }
      }
      if (index >= 0) {
        this.adItems.splice(index, 1);
      }
    },
    onAdShow: (adId?: string): void => {

    },
    onAdExposure: (adId?: string): void => {

    }
  }
  mRenderCallBack:AMPSNativeRenderListener = {
    renderSuccess: (adWrapper: AMPSNativeAdWrapper): void => {
      let ad = new AdItem(adWrapper)
      this.adItems.splice(2, 0, ad)
    },
    renderFailed: (adWrapper: AMPSNativeAdWrapper): void => {

    }
  }

  private callback: AMPSNativeAdListener = {
    loadOk: (adItems: AMPSNativeAdWrapper[]): void => {
      for (let adItemsElement of adItems) {
        adItemsElement.interactCallBack = this.mInterCallback
        adItemsElement.renderCallBack = this.mRenderCallBack
        adItemsElement.setVideoPlayConfig(new AMPSAdVideoPlayConfigBuilder()
          .videoSoundEnable(true)
          .videoAutoPlayType(AMPSVideoAutoPlayType.AUTO_PLAY)
          .videoLoopReplay(true)
          .build())
        adItemsElement.setVideoPlayListener({
          onVideoReady: () => {
            console.error("video::时长===" + adItemsElement.getVideoDuration())
          },
          onVideoPlayStart: () => {
            console.error("video::播放了？")
          },
          onVideoPause: () => {
            console.error("video::播放暂停了？")
          },
          onVideoResume: () => {
            console.error("video::暂停到播放？")
          },
          onVideoPlayComplete: () => {
            console.error("video::播放完成了？")
          },
          onVideoPlayError: (code, extra) => {
            console.error("video::错误？")
          }
        })
        adItemsElement.renderAd()
      }
    },
    loadFail: (code: number, message: string): void => {
      //promptAction.showToast({ message })
    }
  }
  ad?: AMPSNativeAd

  aboutToAppear(): void {
    for (let i = 0; i < this.arr.length; i++) {
      let o = new Item()
      o.index = i
      o.message = this.arr[i]
      this.adItems.push(o)
    }

    let option: ampsAd.AdOptions = {
      spaceId:'118007'//需要SDK方配置可用的测试spaceId
    }
    //SDK外部调用加载广告
    this.ad = new AMPSNativeAd(this.getUIContext(), option, this.callback)
    this.ad.load()

  }

  aboutToDisappear(): void {
  }

  @Builder
  buildBody(wrapper: AMPSNativeAdWrapper) {
    Stack() {
      if (wrapper.getMaterialType() === AMPSMaterialType.SINGLE_IMG) {
        Image(wrapper.getMainImageUrl())
          .width('100%')
          .height(200)
          .id(this.clickIds.addAdId(util.generateRandomUUID()))//设置组件Id，需要全局保证唯一性，涉及计费
          .onClick((e) => {
            wrapper?.getClickHandler()(this.getUIContext(), e,
              AMPSAdItemClickType.CLICK)
          })
      } else if (wrapper.getMaterialType() === AMPSMaterialType.GROUP_IMG) {
        ForEach(wrapper.getImgList(), () => {
          Image(wrapper.getMainImageUrl())
            .width('100%')
            .height(200)
        })
      } else {
        Stack() {
          if (wrapper.getMainImageUrl()) {
            Image(wrapper.getMainImageUrl())
              .width('100%')
              .height(200)
              .id(this.clickIds.addAdId(util.generateRandomUUID()))//设置组件Id，需要全局保证唯一性，涉及计费
              .onClick((e) => {
                wrapper?.getClickHandler()(this.getUIContext(), e,
                  AMPSAdItemClickType.CLICK)
              })
          }
          if (wrapper.getVideoUrl()) {
            // 展示视频
            Column() {
              AMPSBuildNativeAdVideoView(wrapper)
            }.width(200).height('100%')

          }
        }.width('100%')
        .height(200)
      }
      if (wrapper.getDescription()) {
        Row() {
          Text(wrapper.getDescription())
            .width('100%')
            .layoutWeight(1)
            .fontSize(14)
            .fontColor(Color.White)
            .textAlign(TextAlign.Start)
            .padding(5)
            .textShadow({ radius: 2, offsetY: 2, color: Color.Black })

          if (wrapper.getActionText()) {
            Button(wrapper.getActionText())
              .type(ButtonType.Normal)
              .height(20)
              .backgroundColor('#fffa97fa')
              .fontColor(Color.White)
              .fontSize(12)
              .border({ radius: 5, color: Color.White, width: 1 })
              .shadow({ radius: 5, color: '#fffa97fa', offsetY: 3 })
              .padding({
                left: 5,
                right: 5,
                top: 1,
                bottom: 1
              })
              .margin({ right: 10, bottom: 5, top: 5 })
              .id(this.clickIds.addAdId(util.generateRandomUUID()))//设置组件Id，需要全局保证唯一性，涉及计费
              .onClick((e) => {
                wrapper?.getClickHandler()(this.getUIContext(), e,
                  AMPSAdItemClickType.CLICK)
              })
          }
        }

      }
    }.margin(10).shadow({ radius: 10, color: Color.Black, offsetY: 5 }).borderRadius(10).height(200)
  }

  build() {
    Row() {
      Column() {
        Row() {
          List() {
            ForEach(this.adItems, (item: Item, index) => {
              ListItem() {
                Column() {
                  if (item instanceof AdItem && !item.wrapper.isNativeExpress()) {
                    AMPSNativeContainer({
                      mNativeWrapper: item.wrapper,
                      buildContent: () => {
                        this.buildBody(item.wrapper)
                      }
                    }).id(this.rootComponentId+index).onAppear(() => {//TODO 这里需要知道rootComponentId不同Item需要创建不一样得id所以这里，我简单+index，但是在开发中，最好将Item作为一个组件，每个Item将会拥有一个rootComponentId = util.generateRandomUUID();
                      //需要传入根id和设置了点击事件的id
                      item.wrapper.prepare(
                        this.rootComponentId+index,
                        this.getUIContext(), this.clickIds,
                        new AMPSArrayList<string>())
                    })
                  } else {
                    Text(`第${item.index + 1}条=${item.message}`)
                      .height("120")
                      .width("100%")
                      .backgroundColor(Color.Blue)
                      .margin(10)
                      .textAlign(TextAlign.Center)
                  }
                }.width("100%")
              }
            })
          }.width("100%")
          .height("100%")

        }.width("100%")
      }.width('100%').height("100%")
    }
  }
}