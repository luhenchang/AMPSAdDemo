import { http } from '@kit.NetworkKit'
import { SerialUtil } from 'biz.beizi.adn'
import { S2SRequestModel, S2SResponseModel } from '../data/S2SResponseModel'

/**
 * 只是提供了一个简陋能通过的网络请求案例。开发者可以根据业务和架构自行处理。
 */
export interface  S2SRequestParams{
  bidToken: string
  spaceId: string
  mAdType: string
  cpmBidFloor: string
  channel?:string
  ext?:string
  id?:string

}
export class S2SHttpUtil {
  //相关文档请参考服务端文档
  static async getImpAdInfoByHttp(params:S2SRequestParams): Promise<S2SResponseModel | undefined> {
    let httpRequest = http.createHttp()
    const url = "http://api-test.g1ad.net/api/s2s/ad/getAd"
    const header: Record<string, string | object> = {
      "Content-Type": "application/json",
    }
    //1-激励视频；2-开屏；3-插屏；6-原生
    const requestBody = new S2SRequestModel()
    requestBody.sdkToken = params.bidToken
    requestBody.channel = "sdktest"
    requestBody.ext = "{\"source\":\"sdktest\"}"
    requestBody.id = SerialUtil.generateAdRequestSessionID()
    requestBody.ip = "192.168.112.1"
    requestBody.ts = Date.now()
    requestBody.adReqInfos = [
      {
        adType: params.mAdType,
        cpmBidFloor: params.cpmBidFloor,
        spaceID: params.spaceId
      }
    ]
    let extraBody = JSON.stringify(requestBody)
    const options: http.HttpRequestOptions = {
      method: http.RequestMethod.POST,
      extraData: extraBody,
      header: header
    }
    try {
      let res = await httpRequest.request(url, options)
      let result = res.result as string
      let s2sModel = JSON.parse(result) as S2SResponseModel
      return s2sModel
    } catch (e) {
      console.error("s2s request erro:", e)
      return undefined
    }
  }
}