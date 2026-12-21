# macOS 开发交接 · 0.0.5

已在 Intel Mac 上构建并运行 Release，验证 IPv4 隧道通信。当前目标为独立分发的桌面应用，未启用 App Sandbox，未按 Mac App Store 的 Network Extension 模式实现。

## 构建环境

使用 macOS 13 或更新系统、Xcode 及其命令行工具、Flutter 3.47 或更新版本、CMake 3.18 或更新版本。插件使用 Swift Package Manager。Apple Silicon 和 Intel 的目标架构由 Xcode 的 ARCHS 决定。

在工程根目录执行以下命令。

```sh
flutter pub get
flutter gen-l10n
flutter build macos --release
open build/macos/Build/Products/Release/zerotier_one_flutter.app
```

也可以在 Xcode 中打开 macos/Runner.xcworkspace。Runner 的 Build ZeroTier Core 阶段调用 macos/build_core.sh，将同架构核心和 zt-tunnel-v2 辅助服务分别安装到 `Contents/MacOS/zerotier-core` 和 `Contents/MacOS/zt-tunnel-v2`，并按 Xcode 签名身份签名。未选择正式身份时使用本地临时签名。对外分发前仍需处理 Developer ID 签名和公证。

## 初版范围

- 原生窗口标题栏、菜单栏图标、Dock 重开、登录启动和系统强调色联动。登录启动引用实际应用路径，移动应用后请重新设置。
- Flutter 通过回环 TCP 和独立核心通信。首次连接通过 SMAppService 注册应用包内的 LaunchDaemon。将整个应用安装到 /Applications 后启动，在系统设置 → 通用 → 登录项与扩展中允许后台运行，回到应用点击连接。若系统撤销许可，需重新启用。服务只处理当前控制台用户、匹配构建时签名哈希的核心进程发来的 XPC 请求。接口由核心持有，断开时关闭，服务继续运行。无需保存管理员密码。
- 服务标识为 com.zerotier.one.zerotierOneFlutter.tunnel.v2。用 launchctl print system/com.zerotier.one.zerotierOneFlutter.tunnel.v2 检查状态。更新时需一并更新核心和服务，重新注册变更的服务并按系统提示重新批准。勿直接在构建缓存内注册正式使用的应用。
- 在测试网络中用 ifconfig 和 netstat -rn 确认虚拟地址及托管路由，核对默认路由保持不变。用 route -n get 确认测试节点走新接口，再用 ping -S 指定虚拟源地址测试。若显示已连接却无法收发，检查 netstat -ibn -I 接口名 的错误计数和 netstat -anv -f system 中 utun 的接收缓冲区。断开后检查临时接口和路由已移除。
- 全局路由仅接受控制器下发的默认路由。开启后使用两个 /1 前缀覆盖该地址族的默认出口，保留更具体的路由和原有默认路由。核心 UDP 套接字绑定到底层主接口，避免外层数据再进入隧道。没有默认路由时不会从其他托管路由推测网关。
- DNS 支持不使用、网络下发、自定义三种模式。网络下发模式可包含搜索域。服务通过 SCDynamicStore 临时键发布解析器，不改写物理网络服务的持久设置。用 scutil --dns 和 dscacheutil -q host -a name 域名 检查。断开或杀掉核心后检查服务键消失、解析器和路由恢复。IPv6 端到端通信、路由冲突及睡眠唤醒仍需按网络环境验证。
- 测试时优先使用独立测试网络。授权前核对下发的路由，避免与本地网络冲突。

## 建议反馈

请记录 Mac 型号、CPU 架构、系统版本、Flutter 和 Xcode 版本。分别关注冷启动与核心探测、授权和取消、虚拟地址和路由、节点间通信、断开后接口回收、关闭到菜单栏、Dock 恢复与 Command-Q 退出。报告问题时请隐藏网络 ID、节点身份、令牌和私钥。
