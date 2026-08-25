export class S2SRequestModel {
  adReqInfos?: AdReqInfos[];
  channel?: string;
  ext?: string;
  id?: string;
  ip?: string;
  sdkToken?: string;
  ts?: number;
}

export class AdReqInfos {
  adType?: string;
  cpmBidFloor?: string;
  spaceID?: string;
}


export class S2SResponseModel {
  status?: number;
  errMsg?: string;
  reqId?: string;
  respToken?: string;
  adResponse?: AdResponse[];
  ts?: number;
}

export class AdResponse {
  id?: string;
  spaceID?: string;
  adType?: string;
  price?: string;
  crid?: string;
  wurl?: string;
  lurl?: string;
}
