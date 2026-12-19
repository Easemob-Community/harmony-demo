// Demo 入口 Ability：初始化环信 5.x SDK 并接入 @emkit/harmony

import { UIAbility, AbilityConstant, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { ChatClient, ChatOptions, AppParam } from '@easemob/chatsdk';
import { APP_KEY } from '../easemobConfig';

/**
 * EntryAbility — 负责在应用启动时使用 AppKey 初始化环信 SDK（SDK 初始化由宿主直接完成，kit 不中转）
 */
export default class EntryAbility extends UIAbility {
  onCreate(_want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    const param: AppParam = { appKey: APP_KEY };
    const options = new ChatOptions(param);
    ChatClient.getInstance().init(this.context, options);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index');
  }
}
