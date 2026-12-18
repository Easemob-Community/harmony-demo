import {ChatClient, ChatOptions} from '@easemob/chatsdk';
import {APP_KEY} from './easemobConfig';

export function initSDK(context: Context): void {
  const options = new ChatOptions({appKey: APP_KEY});
  ChatClient.getInstance().init(context, options);
}

export function login(userId: string, token: string): Promise<void> {
  return ChatClient.getInstance().loginWithToken(userId, token);
}

export async function sendMessage(
  to: string,
  content: string,
  chatType: string,
): Promise<void> {
  const msg = ChatMessage.createTextSendMessage(to, content);
  msg.chatType = chatType;
  await ChatClient.getInstance().chatManager()?.sendMessage(msg);
}
