import { describe, it, expect } from '@ohos/hypium';
import { abilityDelegatorRegistry, Driver, On, ON } from '@kit.TestKit';
import { Ability, UIAbility, Want } from '@kit.AbilityKit';
import { Component } from '@ohos.UiTest'

// const delegator = abilityDelegatorRegistry.getAbilityDelegator()
// const bundleName = abilityDelegatorRegistry.getArguments().bundleName;

function sleep(time: number) {
  return new Promise<void>((resolve: Function) => setTimeout(resolve, time));
}

let isFirst = true
export function abilityTest() {
  describe('ActsAbilityTest', () => {
    it('testUiExample', 0, async (done: Function) => {
      console.info("uitest: TestUiExample begin");
      let delegator = abilityDelegatorRegistry.getAbilityDelegator()
      let bundleName = abilityDelegatorRegistry.getArguments().bundleName;
      //start tested ability
      const want: Want = {
        bundleName: bundleName,
        abilityName: 'EntryAbility'
      }
      await delegator.startAbility(want);
      await sleep(1000);
      //CHECK TOP DISPLAY ABILITY
      // await delegator.getCurrentTopAbility().then((Ability: UIAbility) => {
      //   console.info("get top ability");
      //   expect(Ability.context.abilityInfo.name).assertEqual('EntryAbility');
      //   Ability.context.currentHapModuleInfo.routerMap.toString()
      // })

      try {
        let ability:UIAbility = await delegator.getCurrentTopAbility()
        if (ability.context.abilityInfo.name !== 'EntryAbility'){
          console.log('ability.context.abilityInfo.name !== EntryAbility')
          await delegator.startAbility(want);
          await sleep(1000);
        }else {
          console.log('ability.context.abilityInfo.name == EntryAbility')
        }
      } catch (e) {
        console.log('getCurrentTopAbility-error')
        await delegator.startAbility(want);
        await sleep(1000);
      }
      //ui test code
      //init driver
      let driver = Driver.create();
      //开屏页面
      if (isFirst) {
        await driverFindComponents(driver, ON.type('Text'), '跳转')
        //await driver.delayMs(1000);
        isFirst = false
      }

      let buttonSplash = await driverFindComponent(driver, ON.text('开屏广告测试'))
      console.log('button开屏广告测试----'+buttonSplash)
      await driver.delayMs(1000)
      await buttonSplash?.click()
      await driver.delayMs(1000)

      let splashListItemButton = await driverFindComponent(driver,ON.id('item01'))
      await driver.delayMs(1000)
      await splashListItemButton?.click()
      await driver.delayMs(5000)

      let buttonSplashPush = await driverFindComponent(driver, ON.text('加载开屏广告'))
      await buttonSplashPush?.click()
      await driver.delayMs(5000)

      let buttonSplashBack = await driverFindComponent (driver,ON.text("返回"))
      await buttonSplashBack?.click()
      await driver.delayMs(1000)

      let buttonSplashListBack = await driverFindComponent (driver,ON.text("返回"))
      await buttonSplashListBack?.click()
      await driver.delayMs(1000)


      //插屏
      let buttonInter = await driverFindComponent(driver, ON.text('插屏广告测试'))
      console.log('button插屏广告测试----'+buttonInter)
      await driver.delayMs(1000)
      await buttonInter?.click()
      await driver.delayMs(1000)

      let buttonInterPop = await driverFindComponent(driver, ON.text('插屏广告弹窗'))
      await buttonInterPop?.click()
      await driver.delayMs(3000)
      let closeButton =  await driverFindComponent(driver,ON.text("关闭"))
      await closeButton?.click()
      await driver.delayMs(1000)

      let buttonInterBack = await driverFindComponent(driver,ON.text("返回"))
      await buttonInterBack?.click()
      await driver.delayMs(1000)


      //原生
      let buttonNative = await driverFindComponent(driver, ON.text('原生广告测试'))
      console.log('button原生广告测试----'+buttonNative)
      await driver.delayMs(1000)
      await buttonNative?.click()
      await driver.delayMs(1000)

      let buttonNativePush = await driverFindComponent(driver, ON.text('进入原生广告测试页'))
      await buttonNativePush?.click()
      await driver.delayMs(5000)

      let buttonNativeBack = await driverFindComponent(driver, ON.text("返回"))
      await buttonNativeBack?.click()
      await driver.delayMs(1000)

      let buttonNativeBack1 = await driverFindComponent(driver, ON.text("返回"))
      await buttonNativeBack1?.click()
      await driver.delayMs(1000)

      //结束
      await driver.pressBack();
      done();
    })
  })
}
/**
 * 根据On类型检测到相关的Component，直到根据具体的文本内容寻找相匹配的目标控件。
 * 将最终的控件返回给调用者
 * @param driver
 * @param on 控件查询目标的特点
 * @param searcher 匹配控件的文本
 */
async function driverFindComponent(driver: Driver, on: On): Promise<Component | undefined> {
  let countId = -1
  let count = 0
  return new Promise((resolve, reject) => {
    let button: Component | undefined
    countId = setInterval(async () => {
      button = await driver.findComponent(on)
      count++
      if (count > 100) {
        clearInterval(countId)
        resolve(undefined)
      }
      if (button) {
        clearInterval(countId)
        resolve(button)
      }
    }, 500)
  })
}

/**
 * 根据On类型检测到相关的Component数组，直到根据具体的文本内容寻找相匹配的目标控件。
 * 将最终的控件返回给调用者
 * @param driver
 * @param on 控件查询目标的特点
 * @param searcher 匹配控件的文本
 * @returns
 */
async function driverFindComponents(driver: Driver, on: On, searcher: string): Promise<Component | undefined> {
  let countId = -1
  let count = 0
  let index = 0
  return new Promise((resolve, reject) => {
    //标记，保证上一次findComponents走完和上一次while循环走完
    let flag: boolean = true
    countId = setInterval(async () => {
      count++
      if (flag === false){
        return
      }
      if (count > 100) {
        clearInterval(countId)
        resolve(undefined)
        return
      }
      flag = false
      let components = await driver.findComponents(on)
      flag = true
      if (!components) {
        return
      }
      index = 0
      if (components.length > 0) {
        let text = await components[index].getText()
        if (text){
          flag = false
        }
        while (text) {
          if (text.search(searcher) > -1) {
            clearInterval(countId)
            resolve(components[index])
            break
          }
          index++
          if (components.length <= index) {
            flag = true
            break
          }
          text = await components[index].getText()
        }
      }
    }, 500)
  })
}