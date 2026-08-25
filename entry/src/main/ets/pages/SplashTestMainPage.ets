import { MaterialStyleItemUI } from '../components/MaterialStyleItemUI';
import { ItemModel } from '../data/ItemModel';
import PageViewModel from '../viewmodel/SplashListPageViewModel';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { router } from '@kit.ArkUI';
import { SplashTopBarView } from '../components/SplashTopBarView';

@Entry
@Component
struct SplashTestMainPage {
  @State spaceId: string = '15288';

  build() {
    Column() {
      // 顶部栏
      SplashTopBarView($r('app.string.splash_ad'))
      Row({ space: 5 }) {
        Text("spaceId:")
        TextInput({ placeholder: '请输入spaceId', text: $$this.spaceId }).layoutWeight(1)
      }
      .width('80%')

      List() {
        LazyForEach(PageViewModel.getSplashListData(), (item: ItemModel) => {
          ListItem() {
            MaterialStyleItemUI({ item: item, spaceId: this.spaceId })
          }
          .onClick(() => {
            hilog.debug(0x0000, 'ksadsdk', 'item target url is:' + item.title);
            router.pushUrl({
              url: item.targetPage,
            });
          })
        }, (item: ItemModel, index?: number) => index + JSON.stringify(item))
      }.width('100%').height('100%')
    }
    .height('100%')
    .width('100%')
  }
}