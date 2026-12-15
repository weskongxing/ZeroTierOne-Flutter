# ZeroTierOne-Flutter 开发迁移与二次开发指南 (`DEV_HANDOFF`)

本文档面向将本仓库迁移至新环境或新工作流继续开发的开发者，涵盖目录约定、构建依赖、核心模块接口、扩展点与已踩坑记录。

---

## 1. 环境要求

| 工具 | 已验证版本 | 说明 |
| --- | --- | --- |
| Flutter / Dart | Flutter `3.50.0` / Dart `3.14.0` | 需支持 Dart 3.14+ 语法与 `prism_ui` |
| Windows 构建工具链 | Visual Studio 2022/2026 + CMake + Windows 10/11 SDK | 用于编译 Flutter Windows Runner 与 `native/zerotier_core` |
| Android 构建工具链 | JDK 17、Android SDK (API 35+)、NDK `28.x`、Gradle `9.6.0` | 用于编译 `libZeroTierOneJNI.so` 与 APK |

> [!NOTE]
> 本导出包已完整包含离线 vendored 源码与二进制依赖，迁移后无需额外克隆子模块：
> - `packages/prism_ui/` — FlClash 液态玻璃 UI 库 (`v0.1.3`，含 `shaders/liquid_glass.frag`)
> - `externals/ZeroTierOne/` — ZeroTierOne `jni/1.12.2` 核心源码
> - `native/zerotier_core/third_party/wintun/` — 官方签名 Wintun `0.14.1`（`amd64` / `arm64`）

---

## 2. 仓库目录结构与职责边界

```text
ZeroTierOne-Flutter/
├── lib/
│   ├── main.dart                     # 跨平台入口：按平台注入 Android / Desktop 引擎与桥接
│   ├── app.dart                      # 根组件：动态取色、UiStyleRegistry、BannerHost、托盘同步
│   ├── core/
│   │   ├── zerotier_engine.dart      # 平台无关核心接口（ZeroTierEngine / AndroidSystemBridge / DesktopSystemBridge）
│   │   └── qr_image_decoder.dart     # 纯 Dart 二维码图片解码（image + zxing2）
│   ├── data/
│   │   ├── models.dart               # 不可变业务与设置模型（含 UiStyleId、AppearanceSettings、DesktopPlatformSettings 等）
│   │   ├── zerotier_store.dart       # 原子持久化 zt_flutter_state.json、moons.d/、planet.custom、自动运行目标解析
│   │   └── zerotier_validators.dart  # 16位 Network ID / 10位 Node/Moon ID / IPv4 & IPv6 / QR 文本提取校验
│   ├── l10n/                         # 简体中文、繁體中文、English ARB 与 prism_ui 本地化委托
│   ├── providers/
│   │   └── app_providers.dart        # Riverpod 3.x 状态与 ZeroTierController 业务编排
│   ├── ui/
│   │   ├── icons/app_glyphs.dart     # prism_ui 线条图标映射
│   │   ├── style/ui_style_engine.dart# 可扩展 UI 风格引擎接口 & MaterialYouUiStyleEngine
│   │   ├── widgets/app_widgets.dart  # 统一页面脚手架、液态玻璃卡片/开关/菜单/对话框/无接缝 QR
│   │   └── shell/
│   │       ├── mobile_shell.dart     # 移动端外壳：悬浮 NavigationDock / 停靠 NavigationBar / 平板侧边栏
│   │       └── desktop_shell.dart    # 桌面端外壳：常驻可折叠 NavigationSidebar
│   ├── features/                     # 共享业务页面
│   │   ├── networks/                 # 网络列表（支持宽屏主从双栏）、加入网络、网络详情
│   │   ├── peers/                    # 在线节点 / Moon / 自定义 Planet
│   │   ├── settings/                 # 设置页、FlClash 风格外观与液态玻璃切换页
│   │   ├── tiles/                    # Android 8 槽位控制中心快捷开关管理页
│   │   └── about/                    # 关于与开源声明页
│   └── platform/                     # 平台专属代码严格隔离目录
│       ├── android/                  # Android MethodChannel 引擎、设置分块、相机/相册扫码页
│       └── desktop/                  # Windows CoreJob、子进程监督器、自启动、托盘窗口、图片/剪贴板扫码
├── android/
│   └── app/src/main/
│       ├── cpp/CMakeLists.txt        # libZeroTierOneJNI.so（构建期内存打入 4 项秒连/快刷补丁 + 16KB 页对齐）
│       └── kotlin/com/zerotier/one/flutter/
│           ├── MainActivity.kt       # MethodChannel + EventChannel 桥接
│           ├── ZeroTierApp.kt        # 后台线程探针初始化 Node ID + 同步磁贴状态
│           ├── data/                 # 共享读写 files/zt_flutter_state.json
│           ├── vpn/                  # ZeroTierVpnService、TunTapAdapter、ARP/NDP 表、受保护 UDP
│           ├── tiles/                # 8 槽位 ZeroTierTileService$Slot1..Slot8 + VpnPermissionRelayActivity
│           └── system/               # RecentsCardController（隐藏后台）与 BackgroundKeepAliveHelper
├── native/zerotier_core/             # PC 桌面端跨平台 C++ 独立核心（无系统服务）
│   ├── CMakeLists.txt                # 共用同一套 ZeroTierOne 1.12.2 补丁，输出 zerotier-core(.exe)
│   └── src/
│       ├── main.cpp                  # --probe-identity 模式 + IPC 守护 + 父进程 PID 看门狗
│       ├── zt_core_host.{hpp,cpp}    # ZT_Node 封装、DataStore、UDP 收发、快照 JSON 推送
│       ├── tuntap_bridge.{hpp,cpp}   # L2 Ethernet <-> L3 IP 转换（ARP/NDP/网关探测）
│       └── tun_backend.{hpp,cpp}     # Windows Wintun / macOS utun / Linux /dev/net/tun
├── windows/ & linux/ & macos/        # 桌面端 Runner 与 CMake 打包配置
├── packages/prism_ui/                # vendored FlClash 液态玻璃 UI 库
├── externals/ZeroTierOne/            # vendored ZeroTierOne 1.12.2 源码
├── test/                             # 单元与组件测试
└── docs/                             # 设计、交接与验证文档
```

---

## 3. 常见扩展与二次开发指南

### 3.1 新增一种 UI 风格（保留接口扩展方法）
1. 在 `lib/data/models.dart` 的 `enum UiStyleId` 中新增枚举项（如 `miuix('miuix')`）。
2. 在 `lib/ui/l10n/` ARB 文件中补充该风格的多语言显示名，并执行 `flutter gen-l10n`。
3. 新建类实现 `UiStyleEngine`（定义于 `lib/ui/style/ui_style_engine.dart`），实现 `resolveColorScheme`、`buildThemeData` 与 `buildAppRoot`。
4. 在 `UiStyleRegistry._engines` 或应用启动阶段调用 `UiStyleRegistry.register(...)` 注册，外观页（`lib/features/settings/appearance_page.dart`）将自动列出并支持实时切换。

### 3.2 `prism_ui` 开发注意事项
- **不要混用 `material.dart` 导出冲突**：`prism_ui` 导出了自研的 `ThemeData`、`ThemeMode`、`Colors`、`Switch`、`Slider`、`AlertDialog`、`PopupMenu` 等，新页面应引入 `package:flutter/widgets.dart` 与 `package:prism_ui/prism_ui.dart`。
- **顶栏留白规则**：`AppPageScaffold` 底层使用 `PrismScaffold` 悬浮顶栏，若在 `AppPageScaffold` 外部 `build(context)` 构造 `ListView` 的 `padding`，顶部需使用 `MediaQuery.paddingOf(context).top + pageToolbarHeight + 8`（让内容初态位于顶栏下方，滚动时可滑入液态玻璃顶栏背后）。
- **宽屏布局 vs 运行平台解耦**：Android 平板横屏时会启用双栏布局（`isDesktopLayout = true`），但运行平台仍为 Android（`isDesktopPlatform = false`）。新增平台相关功能时务必判断 `isDesktopPlatform` 而非屏幕宽度。

### 3.3 PC 桌面端核心进程与零残留机制
- **IPC 协议**：Flutter 端（`DesktopCoreSupervisor`）监听 `127.0.0.1:0` 随机回环端口并生成 128-bit 一次性随机 `--token`，通过行分隔 JSON（NDJSON）下发 `connect / disconnect / reconfigure / orbit / deorbit / reloadPlanet / refreshPeers / resetIdentity / shutdown` 命令，并接收 `hello` 与 `snapshot` 事件。
- **双重防残留**：
  1. `WindowsCoreJob`（`lib/platform/desktop/core_job_windows.dart`）在 Windows 上绑定 `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE (0x2000)`；
  2. `native/zerotier_core/src/main.cpp` 中 `startParentWatchdog(parent_pid)` 通过 `OpenProcess(SYNCHRONIZE)` + `WaitForSingleObject`（Windows）或 `kill(parentPid, 0)`（Unix）以及 IPC Socket EOF 监听父进程存活，父进程退出后自动卸载网卡/路由并退出。
- **Wintun 权限提示**：Windows 下创建 Wintun 虚拟网卡及配置路由需要管理员权限；普通权限下 `--probe-identity` 可正常生成节点 ID，实际连接隧道时需以管理员身份运行或在 `DesktopCoreSupervisor` 中按需走 UAC 提权拉起 `zerotier-core.exe`。

### 3.4 Android 端原生共享状态机制
- Flutter `path_provider` 的 `getApplicationSupportDirectory()` 在 Android 上映射到 `context.filesDir`，与 Kotlin `ZeroTierStore` 读写同一文件 `files/zt_flutter_state.json`。
- 因此即使用户关闭 Flutter UI，在下拉控制中心点击 8 个 `ZeroTierTileService` 快捷磁贴之一，原生层依然能读取网络配置与 Moon/Planet 设置并冷启动 `ZeroTierVpnService`。

---

## 4. 迁移后首次构建命令清单

### 通用初始化
```powershell
flutter pub get
flutter gen-l10n
flutter analyze lib test
flutter test -r expanded
```

### Windows 本地构建
```powershell
flutter build windows --release
# 产物位置：build/windows/x64/runner/Release/
# 包含：zerotier_one_flutter.exe、zerotier-core.exe、wintun.dll
```

### Android APK 构建与 ADB 安装
```powershell
flutter build apk --debug
# 或 Release：flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

### Linux / macOS 说明
- **Linux**：`linux/CMakeLists.txt` 已接入 `native/zerotier_core` 编译与安装，需在 Linux 环境下执行 `flutter build linux --release`（依赖 `libgtk-3-dev`、`libayatana-appindicator3-dev`）。
- **macOS**：`native/zerotier_core/src/tun_backend.cpp` 已内置 `utun` 后端；在 macOS 上构建时需将 `native/zerotier_core` 编译产出 `zerotier-core` 拷贝进 `.app/Contents/MacOS/`（或在 Xcode Run Script Phase 中调用 `cmake --build`）。

---

## 5. 已知构建注意事项与排错备忘

1. **Windows 上 Kotlin 2.4 增量缓存锁文件问题**：`android/gradle.properties` 中已显式设置 `kotlin.incremental=false`，可避免 Windows 下 Gradle 编译插件 Kotlin 代码时出现 `Could not close incremental caches` 错误。
2. **Windows CMake `-DUNICODE` 隔离**：`native/zerotier_core/CMakeLists.txt` 中通过 `remove_definitions(-DUNICODE -D_UNICODE)` 隔离了 Flutter Windows 根 CMake 注入的宽字符宏，确保 ZeroTierOne 上游 `osdep/OSUtils.cpp` 正常编译，修改根 `windows/CMakeLists.txt` 时请保留该配置。
3. **本地代理环境下运行 `flutter test`**：若开发环境设置了 `http_proxy` / `https_proxy` 且代理拦截了回环地址，可能导致 `flutter test` 的本地 WebSocket 报 `403`；设置 `NO_PROXY=127.0.0.1,localhost` 或在测试命令前清空代理环境变量即可解决。
4. **后续可优先完善的增量方向**：
   - Windows 非管理员启动 GUI 时，在点击连接网络前自动通过 `ShellExecuteExW("runas")` 按需提权拉起 `zerotier-core.exe`（当前已预留 `--parent-pid` 跨提权边界看门狗）；
   - macOS Xcode 工程集成 `native/zerotier_core` 编译脚本与签名配置；
   - 按需基于 `UiStyleEngine` 扩展新的 UI 风格（如 Miuix / Cupertino / Fluent）。
