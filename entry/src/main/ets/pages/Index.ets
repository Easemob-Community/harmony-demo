// 环信 UIKit 5.x 鸿蒙 Demo 主页面：
// - 未登录态：输入账号密码，通过 server-demo 获取 token 并调用 emKitSdk.login
// - 已登录态：Navigation + HarmonyNavAdapter + EmKitPageBuilder，挂载会话列表与通讯录 Tab，
//   绑定全部一期意图跳转，并监听 feature.unavailable 事件提示「下期见」。

import { ChatClient } from '@easemob/chatsdk';
import {
  emKit,
  emKitSdk,
  HarmonyNavAdapter,
  EmKitPageBuilder,
  ConversationListPage,
  ContactListPage,
  PageIds,
  EventNames,
  CatalogIntents,
  ConversationType,
  ConversationTapPayload,
  ChatInfoTapPayload,
  GroupDetailMembersTapPayload,
  NewChatContactTapPayload,
  ContactTapPayload,
  FeatureUnavailablePayload,
  ConnectionChangedPayload,
  KitConnectionState,
  ChatPageParam,
  GroupPageParam,
  FlowNames,
  GroupCreateFlowData,
} from '@emkit/harmony';
import { fetchDemoToken } from '../demoAuthService';

@Entry
@Component
struct Index {
  private _navStack: NavPathStack = new NavPathStack();
  private _passwordCache: string = 'emkit-e2e-pass';

  @State private _username: string = 'emkit_harmony_a';
  @State private _password: string = 'emkit-e2e-pass';
  @State private _loggedIn: boolean = false;
  @State private _loading: boolean = false;
  @State private _connText: string = '未连接';
  @State private _toastText: string = '';

  aboutToAppear(): void {
    const self = this;
    const navAdapter = new HarmonyNavAdapter(this._navStack);

    // 接入 @emkit/harmony（kit 只和 SDK 打交道，token 通过 Demo 层回调提供）
    emKitSdk.setup(ChatClient.getInstance(), {
      tokenProvider: async (userId: string): Promise<string> => {
        const resp = await fetchDemoToken(userId, self._passwordCache);
        return resp.token;
      },
      navAdapter: navAdapter,
      onSetup: (): void => {
        // 绑定会话点击 → 打开聊天页
        emKit.intents.bind(CatalogIntents.conversationTap, (p: ConversationTapPayload): void => {
          const chatParam: ChatPageParam = {
            conversationId: p.conversationId,
            type: p.type,
          };
          self._navStack.pushPathByName(PageIds.chat, chatParam as Object);
        });

        // 绑定发起聊天 / 联系人点击 → 打开单聊页
        emKit.intents.bind(CatalogIntents.newChatContactTap, (p: NewChatContactTapPayload): void => {
          const chatParam: ChatPageParam = {
            conversationId: p.userId,
            type: ConversationType.Single,
          };
          self._navStack.pushPathByName(PageIds.chat, chatParam as Object);
        });
        emKit.intents.bind(CatalogIntents.contactTap, (p: ContactTapPayload): void => {
          const chatParam: ChatPageParam = {
            conversationId: p.userId,
            type: ConversationType.Single,
          };
          self._navStack.pushPathByName(PageIds.chat, chatParam as Object);
        });

        // 绑定新建聊天 / 好友申请 / 群列表 / 群详情 / 群成员入口
        emKit.intents.bind(CatalogIntents.conversationsNewChatTap, (): void => {
          self._navStack.pushPathByName(PageIds.newChat, '');
        });
        emKit.intents.bind(CatalogIntents.conversationsCreateGroupTap, (): void => {
          const createData: GroupCreateFlowData = { memberIds: [], allowMemberInvite: true };
          emKit.runFlow(FlowNames.groupCreateFlow, createData).catch((): void => {});
        });
        emKit.intents.bind(CatalogIntents.contactListRequestsTap, (): void => {
          self._navStack.pushPathByName(PageIds.contactRequestList, '');
        });
        emKit.intents.bind(CatalogIntents.contactListGroupsTap, (): void => {
          self._navStack.pushPathByName(PageIds.groupList, '');
        });
        emKit.intents.bind(CatalogIntents.chatInfoTap, (p: ChatInfoTapPayload): void => {
          if (p.type === ConversationType.Group) {
            const gp: GroupPageParam = { groupId: p.conversationId };
            self._navStack.pushPathByName(PageIds.groupDetail, gp as Object);
          }
        });
        emKit.intents.bind(CatalogIntents.groupDetailMembersTap, (p: GroupDetailMembersTapPayload): void => {
          const gp: GroupPageParam = { groupId: p.groupId };
          self._navStack.pushPathByName(PageIds.groupMemberList, gp as Object);
        });
      },
    });

    // 监听连接状态
    emKitSdk.onConnectionChanged((p: ConnectionChangedPayload): void => {
      if (p.state === KitConnectionState.Connected) {
        self._connText = '已连接';
      } else if (p.state === KitConnectionState.Connecting) {
        self._connText = '连接中';
      } else {
        self._connText = '未连接';
      }
    });

    // 监听后续期功能入口点击事件：Demo 统一提示「下期见」
    emKit.onEvent(EventNames.featureUnavailable, (payload: Object): void => {
      const p = payload as FeatureUnavailablePayload;
      self._showHint('下期见 (' + p.feature + ')');
    });
  }

  private _showHint(msg: string): void {
    this._toastText = msg;
    setTimeout((): void => {
      if (this._toastText === msg) {
        this._toastText = '';
      }
    }, 2500);
  }

  private async _doLogin(): Promise<void> {
    const uid = this._username.trim();
    if (uid.length === 0) {
      this._showHint('请输入用户 ID');
      return;
    }
    this._passwordCache = this._password;
    this._loading = true;
    try {
      await emKitSdk.login(uid);
      this._loggedIn = true;
      this._showHint('登录成功');
    } catch (e) {
      const msg = (e instanceof Error) ? e.message : '登录失败';
      this._showHint(msg);
    } finally {
      this._loading = false;
    }
  }

  private async _doLogout(): Promise<void> {
    try {
      await emKitSdk.logout();
    } catch (_e) {
      // 忽略登出异常
    }
    this._navStack.clear();
    this._loggedIn = false;
    this._connText = '未连接';
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (!this._loggedIn) {
        // 登录界面
        Column({ space: 16 }) {
          Text('环信 UIKit 5.x 鸿蒙 Demo')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111827')
            .margin({ bottom: 16 })

          TextInput({ placeholder: '用户 ID', text: this._username })
            .width('85%')
            .height(44)
            .onChange((v: string) => {
              this._username = v;
            })

          TextInput({ placeholder: '密码', text: this._password })
            .type(InputType.Password)
            .width('85%')
            .height(44)
            .onChange((v: string) => {
              this._password = v;
            })

          Button(this._loading ? '登录中…' : '登录')
            .width('85%')
            .height(44)
            .enabled(!this._loading)
            .onClick(() => {
              this._doLogin();
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFFFFF')
      } else {
        // 主界面：Navigation 托管全部内置页面，首页为 Tabs
        Navigation(this._navStack) {
          Tabs({ barPosition: BarPosition.End }) {
            TabContent() {
              ConversationListPage()
            }
            .tabBar('会话')

            TabContent() {
              ContactListPage()
            }
            .tabBar('通讯录')

            TabContent() {
              Column({ space: 16 }) {
                Text('当前用户: ' + this._username)
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                Text('连接状态: ' + this._connText)
                  .fontSize(14)
                  .fontColor('#6B7280')
                Button('退出登录')
                  .width('70%')
                  .backgroundColor('#EF4444')
                  .onClick(() => {
                    this._doLogout();
                  })
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
            }
            .tabBar('我的')
          }
          .width('100%')
          .height('100%')
        }
        .navDestination(EmKitPageBuilder)
        .mode(NavigationMode.Stack)
        .hideTitleBar(true)
      }

      // 宿主统一反馈提示条
      if (this._toastText.length > 0) {
        Text(this._toastText)
          .fontSize(13)
          .fontColor('#FFFFFF')
          .backgroundColor('#1F2937')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .borderRadius(20)
          .margin({ bottom: 72 })
      }
    }
    .width('100%')
    .height('100%')
  }
}
