import { AMPSNativeAdWrapper } from 'biz.beizi.adn'

@Observed
export class Item {
  index: number = 0
  message: string = ''
}

@Observed
export class AdItem extends Item {
  wrapper: AMPSNativeAdWrapper
  suggestHeight = 200

  constructor(aWrapper: AMPSNativeAdWrapper) {
    super()
    this.wrapper = aWrapper
  }
}