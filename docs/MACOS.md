# macOS 开发交接 · 0.0.5

本次仅完成初步源码适配，尚未在 macOS 上编译、签名或运行。压缩包根目录包含完整工程。当前目标为独立分发的桌面应用，未启用 App Sandbox，未按 Mac App Store 的 Network Extension 模式实现。

## 构建环境

使用 macOS 12 或更新系统、Xcode 及其命令行工具、Flutter 3.47 或更新版本、CMake 3.18 或更新版本。使用 CocoaPods 集成插件时请安装 CocoaPods。Apple Silicon 和 Intel 的目标架构由 Xcode 的 ARCHS 决定。

在工程根目录执行以下命令。

```sh
flutter pub get
flutter gen-l10n
flutter build macos --release
open build/macos/Build/Products/Release/zerotier_one_flutter.app
```

也可以在 Xcode 中打开 macos/Runner.xcworkspace。Runner 的 Build ZeroTier Core 阶段调用 macos/build_core.sh，将同架构核心放在 Contents/MacOS/zerotier-core 并按 Xcode 签名身份签名。未选择正式身份时使用本地临时签名。对外分发前仍需处理 Developer ID 签名和公证。

## 初版范围

- 原生窗口标题栏、菜单栏图标、Dock 重开、登录启动和系统强调色联动。登录启动引用实际应用路径，移动应用后请重新设置。
- Flutter 通过回环 TCP 和独立核心通信。核心先以当前用户打开 utun，再通过系统管理员确认配置接口地址、MTU 和非默认托管路由。应用不保存密码，不安装常驻提权服务。
- 如系统在打开 utun 时就拒绝访问，后续授权步骤无法执行。请记录系统版本及具体报错，后续需评估签名的特权辅助程序或 Network Extension。请勿使用 sudo 启动整个图形客户端。
- 初版隐藏全局路由及系统 DNS 写入选项，保留控制器下发的信息展示。未验证 IPv6 端到端通信、路由冲突及睡眠唤醒。
- 测试时优先使用独立测试网络。授权前核对下发的路由，避免与本地网络冲突。

## 建议反馈

请记录 Mac 型号、CPU 架构、系统版本、Flutter 和 Xcode 版本。分别关注冷启动与核心探测、授权和取消、虚拟地址和路由、节点间通信、断开后接口回收、关闭到菜单栏、Dock 恢复与 Command-Q 退出。报告问题时请隐藏网络 ID、节点身份、令牌和私钥。
