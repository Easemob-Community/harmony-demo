// Demo 层 AppServer 鉴权服务：请求 server-demo /api/login 获取环信登录 token
// 遵循分层边界：所有与 AppServer 的通信仅在 Demo 层实现，UIKit 只通过 tokenProvider 回调索取 token。

import http from '@ohos.net.http';
import { SERVER_DEMO_BASE } from './easemobConfig';

/** server-demo 登录响应结构 */
export interface DemoLoginResponse {
  /** 应用 AppKey */
  appKey: string;
  /** 环信用户 ID */
  easemobUserId: string;
  /** 环信登录 token */
  token: string;
}

/** 请求头接口 */
interface JsonHeader {
  'Content-Type': string;
}

/** 登录请求体接口 */
interface LoginBody {
  username: string;
  password: string;
}

/**
 * 凭账号密码向 server-demo 请求环信登录 token
 */
export async function fetchDemoToken(username: string, password: string): Promise<DemoLoginResponse> {
  const req = http.createHttp();
  try {
    const header: JsonHeader = { 'Content-Type': 'application/json' };
    const body: LoginBody = { username: username, password: password };
    const opts: http.HttpRequestOptions = {
      method: http.RequestMethod.POST,
      header: header as Object,
      extraData: JSON.stringify(body),
      connectTimeout: 10000,
      readTimeout: 10000,
    };
    const resp = await req.request(SERVER_DEMO_BASE + '/api/login', opts);
    const raw = resp.result as string;
    if (resp.responseCode < 200 || resp.responseCode >= 300) {
      throw new Error('server-demo 登录失败(' + String(resp.responseCode) + '): ' + raw);
    }
    return JSON.parse(raw) as DemoLoginResponse;
  } finally {
    req.destroy();
  }
}
