export interface ItemModel {
  title: string
  sub: string
  type: SplashShowType
  targetPage: string
  itemId:string
}

export enum SplashShowType {
  SDK,
  CUSTOM
}

export enum SplashWarnType {
  SDK,
  SDK_BOTTOM,
  CUSTOM,
  CUSTOM_BOTTOM
}