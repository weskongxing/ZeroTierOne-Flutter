# ZeroTierOne-Flutter (`v0.0.5`)

基于 **Flutter** 跨平台框架重构的 [ZeroTierOne-MD3E](https://github.com/weskongxing/ZeroTierOne-MD3E) 客户端，融合 **Material You** 视觉规范、**FlClash (`prism_ui`)** 液态玻璃设计体系，以及严格分层的 **Android 原生 JNI / VPN** 与 **PC 桌面端独立无残留子进程核心**。

## 核心特性

- **Material You + 可扩展 UI 风格引擎**：内置 `UiStyleEngine` / `UiStyleRegistry` 扩展接口，当前提供 Material You（含莫奈动态取色 / 纯黑 AMOLED / 4 种配色风格），方便后续扩展其他 UI 风格。
- **FlClash 液态玻璃体系 (`packages/prism_ui`)**：支持悬浮底栏（`NavigationDock`）/ 停靠底栏（`NavigationBar`）切换、三档液态玻璃模式（`关闭 / 标准 / 极致`）实时预览切换，以及多控件液态玻璃效果（`LensGlass` 开关与滑块、玻璃顶栏按钮、弹出菜单、对话框、通知横幅）。
- **Android 专属能力**：内嵌 ZeroTier 1.12.2 原生 `libZeroTierOneJNI.so`（含 4 项授权后秒连/快刷补丁与 16KB 页对齐）、`ZeroTierVpnService`、8 槽位控制中心快捷磁贴热切换、隐藏最近任务后台卡片、后台保活/电池优化跳转、允许使用移动数据、二维码生成与相机扫码加入。
- **PC 桌面端专属能力（Windows / macOS / Linux）**：
  - 独立下属核心进程 `zerotier-core(.exe)` + Wintun (`wintun.dll`) / `utun` / `/dev/net/tun`，**不注册任何常驻 Windows 服务**。
  - 双重防残留退出：Windows Job Object (`JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`) + `zerotier-core` 父进程 PID 看门狗 + IPC 断连清理，正常退出或强杀客户端均零残留。
  - 「设置 → 后台」分块：开机自启动、启动时静默隐藏到托盘、关闭主窗口最小化到托盘、客户端启动后自动运行、**默认运行网络**设置（优先级：指定默认网络 → 上次连接网络 → 首个网络）。
  - 系统托盘状态图标与右键菜单。

## macOS 初步适配

面向独立分发的 macOS 13+ 桌面客户端。已在 Intel Mac 上构建并运行 Release 版本，验证了 IPv4 隧道通信。请参阅 [macOS 构建与交接说明](docs/MACOS.md)。

## 快速开始

源码仓库不包含预编译的驱动和应用安装包。Windows 构建前，请从 [Wintun 官网](https://www.wintun.net/) 下载 0.14.1，将压缩包内的 `wintun/bin/` 解压到 `native/zerotier_core/third_party/wintun/wintun/bin/`。例如，x64 版本需要 `bin/amd64/wintun.dll`。缺少该文件时无法创建虚拟网卡。

Android Release 构建使用 JDK 21，当前测试版使用调试签名。

```bash
# 1. 拉取 Dart 依赖并生成三语本地化代码
flutter pub get
flutter gen-l10n

# 2. 静态分析与单元/组件测试
flutter analyze lib test
flutter test

# 3. 构建 Windows 桌面端（自动编译 zerotier-core.exe 并拷贝 wintun.dll）
flutter build windows --release

# 4. 构建 Android APK（自动编译 libZeroTierOneJNI.so）
flutter build apk --release --split-per-abi
```

## 开发文档目录

- [docs/DEV_HANDOFF.md](./docs/DEV_HANDOFF.md) — **迁移与二次开发交接指南**（目录结构、构建环境、UI 风格扩展、双端核心架构、已知注意事项）
- [docs/IMPLEMENTATION_PLAN.md](./docs/IMPLEMENTATION_PLAN.md) — 跨平台重构架构设计文档
- [docs/WALKTHROUGH_AND_VERIFICATION.md](./docs/WALKTHROUGH_AND_VERIFICATION.md) — v0.0.1 验证报告与实机截图
