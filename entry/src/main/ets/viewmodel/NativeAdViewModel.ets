import { AdItem, Item } from "../model/Item"
import { ListDataSource } from "./ListDataSource"

export class NativeAdViewModel {

  dataSource?: ListDataSource<Item>

  getDataList(): ListDataSource<Item> {
    let adItems: Item[] = []
    let arr: string[] =
      ["element-1", "element-2", "element-3", "element-4", "element-5", "element-6", "element-7", "element-8",
        "element-9", "element-10"]
    for (let i = 0; i < arr.length; i++) {
      let item = new Item()
      item.index = i
      item.message = arr[i]
      adItems.push(item)
    }
    this.dataSource = new ListDataSource(adItems)
    return this.dataSource
  }

  addData(index: number, item: Item) {
    this.dataSource?.addData(index, item)
  }

  deleteDataByAdId(adId: string | undefined) {
    if (!this.dataSource) {
      return
    }
    for (let i = 0; i < this.dataSource.totalCount(); i++) {
      if (!(this.dataSource.getData(i) instanceof AdItem)) {
        continue;
      }
      let ad = this.dataSource.getData(i) as AdItem;
      if (ad.wrapper.adId == adId) {
        nativeViewModel.deleteData(i)
      }
    }
  }

  deleteData(index: number){
    this.dataSource?.deleteData(index)
  }
}


let nativeViewModel = new NativeAdViewModel()

export default nativeViewModel as NativeAdViewModel