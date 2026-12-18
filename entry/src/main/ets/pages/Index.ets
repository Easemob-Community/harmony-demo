import {initSDK} from '../chatService';

@Entry
@Component
struct Index {
  aboutToAppear(): void {
    initSDK(getContext(this));
  }

  build() {
    Column() {
      Text('环信 UIKit 鸿蒙 Demo')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({top: 120})
      Text('单聊 · 群聊 · 聊天室')
        .fontSize(14)
        .fontColor('#888888')
        .margin({top: 8})
    }
    .width('100%')
    .height('100%')
  }
}
