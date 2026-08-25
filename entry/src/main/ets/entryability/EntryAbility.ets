import { abilityAccessCtrl, AbilityConstant, common, Permissions, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import {
  ampsAd,
  AMPSAdSdk,
  AMPSIInitCallback,
  AMPSInitConfig,
  AMPSSplashAd
} from 'biz.beizi.adn';

export const appId = "12379"

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
  }
  //动态向用户申请跨应用关联权限，保证SDK能获取到广告标识符OAID
  requestPermission(context: Context) {
    let atManager = abilityAccessCtrl.createAtManager();
    const permissions: Array<Permissions> = ['ohos.permission.APP_TRACKING_CONSENT'];
    //requestPermissionsFromUser会判断权限的授权状态来决定是否唤起弹窗
    atManager.requestPermissionsFromUser(context, permissions).then((data) => {
      let grantStatus: Array<number> = data.authResults;
      let length: number = grantStatus.length;
      for (let i = 0; i < length; i++) {
        if (grantStatus[i] === 0) {


          // 用户授权，可以继续访问目标操作
          console.debug('AmpsSdk', 'user grant:' + permissions[i]);
        } else {
          // 用户拒绝授权，提示用户必须授权才能访问当前页面的功能，并引导用户到系统设置中打开相应的权限
          console.debug('AmpsSdk', 'user reject:' + permissions[i]);
          return;
        }
      }
    }).catch((err: Record<string, object>) => {
      console.error('AmpsSdk', `requestPermissionsFromUser failed, code is ${err.code}, message is ${err.message}`);
    });
  }

  //初始化广告SDK
  initAMPSSDK(context: common.Context) {
    context as common.UIAbilityContext
    //===初始化
    let config: AMPSInitConfig = new AMPSInitConfig.Builder(appId, this.context)
      //一下有很多可选参数，按照自己需求来，具体设置可参考文档
      //.set...具体可查看说明文档
      .build()
    let callback: AMPSIInitCallback = {
      initSuccess: (): void => {
        console.log("--------asnp-initSuccess-----")
        this.startSplashAD()
      },
      initializing: (): void => {
        console.log("--------asnp-initializing-----")
      },
      alreadyInit: (): void => {
        console.log("--------asnp-alreadyInit-----")
      },
      initFailed: (code: number, msg: string): void => {
        console.log("--------asnp-initFailed-----")
      }
    }
    AMPSAdSdk.testMode = true
    AMPSAdSdk.init(config, callback)
  }

  //开屏广告
  startSplashAD() {
    let adLoadCallback: ampsAd.CallBack = {
      onLoadSuccess: (): void => {

      },
      onLoadFailure: (code: number, message: string) => {
        console.log('---------------asnp-onLoadFailure----code:' + code.toString() + "----message:" + message);
      },
      onRenderOk: (): void => {
        let windowStage = (getContext() as common.UIAbilityContext).windowStage
        //可以在启动页面使用Stack方式使用开屏。查看AMPSBuildSplashViewPage|SplashAdCustomBuildTestPage|SplashAdCustomBuildBottomTestPage等页面。
        //这里演示showAd方式。
        splashAd.showAd({
          windowStage: windowStage
        })
      },
      onAdShow: (): void => {
        console.log('-------onAdShown-------')
      },
      onAdExposure: (): void => {
        console.log('-------onAdExposure-------')
      },
      onAdClicked: (): void => {
        console.log('-------onAdClicked-------')
      },
      onAdClosed: (): void => {
        console.log('-------onAdClosed-------')
      }
    }
    let option: ampsAd.AdOptions = {
      spaceId: '15288',
    }

    let splashAd: AMPSSplashAd = new AMPSSplashAd(option, adLoadCallback)
    splashAd.load()
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    let windowClass: window.Window = windowStage.getMainWindowSync()
    windowClass.setWindowLayoutFullScreen(true)
    this.requestPermission(this.context)
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      this.initAMPSSDK(this.context)
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
    });
  }
}
