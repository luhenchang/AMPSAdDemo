import { ItemModel, SplashShowType } from "../data/ItemModel";
import { ListDataSource } from "./ListDataSource";

/**
 * Binds data to components and provides interfaces.
 */
export class SplashListPageViewModel {
  /**
   * Get data sources required by the LazyForEach interface.
   *
   * @return {ListDataSource} new ListDataSource(listItems)
   */
  getSplashListData(): ListDataSource<ItemModel> {
    let listItems: Array<ItemModel> = [];
    {
      let itemInfo: ItemModel = {
        title: "开屏广告",
        sub: "无底部自定义logo等类容",
        type: SplashShowType.SDK,
        targetPage: "pages/splash/SplashAdBySDKShowTestPage",
        itemId:'item01'
      }
      listItems.push(itemInfo);
    }
    {
      let itemInfo: ItemModel = {
        title: "开屏广告",
        sub: "有底部自定义logo等类容",
        type: SplashShowType.SDK,
        targetPage: "pages/splash/SplashAdBySDKShowCmBottomTestPage",
        itemId:'item02'
      }
      listItems.push(itemInfo);
    }
    {
      let itemInfo: ItemModel = {
        title: "开屏广告",
        sub: "无底部自定义logo等类容",
        type: SplashShowType.CUSTOM,
        targetPage: "pages/splash/SplashAdCustomBuildTestPage",
        itemId:'item03'
      }
      listItems.push(itemInfo);
    }
    {
      let itemInfo: ItemModel = {
        title: "开屏广告",
        sub: "有底部自定义logo等类容",
        type: SplashShowType.CUSTOM,
        targetPage: "pages/splash/SplashAdCustomBuildBottomTestPage",
        itemId:'item04'
      }
      listItems.push(itemInfo);
    }


    return new ListDataSource(listItems);
  }
}

let pageViewModel = new SplashListPageViewModel();

export default pageViewModel as SplashListPageViewModel;