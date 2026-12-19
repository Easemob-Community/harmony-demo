# 变更日志 (CHANGELOG)

## [0.2.0] - 2026-12-20

- **修改人**：鸿蒙端主程（Antigravity）
- **版本说明**：将 `harmony-demo` 升级为完整 HarmonyOS Stage 模型工程，本地集成 `@emkit/harmony` 0.2.0 与 `@easemob/chatsdk` 5.2.0。
- **变更内容**：
  - 补齐 `AppScope`、`hvigor`、`entry` 模块工程骨架，本地依赖 `../easemob-uikit-harmony5.x/emkit` 与 `chatsdk-5.2.0.har`。
  - 新增 `demoAuthService.ets` 对接本地 `server-demo`（`/api/login`），通过 `tokenProvider` 向 `emKitSdk` 供应登录 token，严守 Demo 与 UIKit 分层边界。
  - 更新 `EntryAbility.ets` 完成环信 SDK 初始化，更新 `Index.ets` 接入登录界面与 `Navigation` + `HarmonyNavAdapter` + `EmKitPageBuilder` 主界面（会话、通讯录、我的三 Tab），并监听 `feature.unavailable` 事件提示「下期见」。
  - 验证 `hvigorw assembleHap -p module=entry@default` 构建通过。
