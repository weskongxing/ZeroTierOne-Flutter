# ZeroTierOne-Flutter v0.0.1 重构与验证报告

已完成基于 Flutter 的 **ZeroTierOne-MD3E** 跨平台重构项目（初始版本 `0.0.1+1`）。

---

## 1. 架构与核心实现摘要

### 1.1 可扩展 UI 风格引擎与 FlClash 液态玻璃体系
- **UI 风格抽象接口**：在 `lib/ui/style/ui_style_engine.dart` 中定义了 `UiStyleId`、`UiStyleEngine`、`UiStyleRegistry` 与 `UiStyleScope`，当前注册并提供 **Material You**（`MaterialYouUiStyleEngine`）一种风格，后续只需注册新的 `UiStyleEngine` 即可无缝扩展额外风格。
- **FlClash `prism_ui` 液态玻璃整合**：内置 vendored `packages/prism_ui`，全面接入移动端悬浮液态玻璃底栏 `NavigationDock` / 贴底 `NavigationBar`、桌面端侧边栏 `NavigationSidebar`、液态玻璃三档模式（关闭 / 标准 / 极致）与多控件液态玻璃效果（`LensGlass` 开关与滑块、玻璃顶栏按钮、`AlertDialog`、`PopupMenu`、`BannerHost`）。
- **图标迁移**：完整迁移 `ZeroTierOne-MD3E` 的 Android 自适应矢量图标/单色图标/快捷磁贴矢量图，并同步生成桌面端 `app_icon.ico`、macOS `AppIcon.appiconset` 及多状态系统托盘图标。

### 1.2 移动端与 PC 端严格分层维护
- **Android 专属层（`lib/platform/android/` + `android/`）**：独立包名 `com.zerotier.one.flutter`，内嵌 16KB 页对齐与 4 项秒连/快刷补丁的 `libZeroTierOneJNI.so`、`ZeroTierVpnService`、8 槽位控制中心快捷磁贴热切换、隐藏后台卡片、后台保活跳转、允许使用移动数据、二维码生成与相机/相册扫码加入，且与 Flutter 共享 `files/zt_flutter_state.json`。
- **PC 桌面端专属层（`lib/platform/desktop/` + `native/zerotier_core/`）**：编译独立子进程 `zerotier-core(.exe)` + 官方签名 Wintun (`wintun.dll`)，不注册常驻 Windows 服务；配备 Windows Job Object + 父进程 PID 看门狗双重无残留保障，并实现「设置 → 后台」完整选项（开机自启动、静默启动、关闭最小化到托盘、启动后自动运行、默认运行网络）与系统托盘交互。

---

## 2. 测试与实机验证结果

### 2.1 静态分析与自动化测试
| 检查项 | 命令 | 结果 |
| --- | --- | --- |
| 静态分析 | `flutter analyze lib test` | 0 Error，0 Warning |
| 单元测试与组件测试 | `flutter test -r expanded` | **7/7 全部通过**（校验器、自动运行默认网络优先级与删除回退、状态持久化、UI 风格注册表与外观页渲染） |

### 2.2 Windows 本地构建与核心生命周期验证
- **构建产物**：`flutter build windows --release` 成功输出 `zerotier_one_flutter.exe`、`zerotier-core.exe` 与 `wintun.dll`（官方签名 0.14.1）。
- **节点探针实测**：`zerotier-core.exe --probe-identity` 返回真实 10 位节点 ID（如 `96e59980d2`）与 `coreVersion: "1.12.2"`，正常生成 `identity.public`、`identity.secret`、`planet`。
- **防残留看门狗实测**：建立本地 IPC 握手并强制终止父进程后，子进程自动退出（`exitCode=0`，残留 `zerotier-core` 进程数 `0`）。
- **GUI 启动实测**：主窗口 `ZeroTier One` 正常启动，自动生成本机节点身份，关闭后零残留进程。

### 2.3 Android 构建与 MuMu 模拟器 ADB 自动化验证
- **构建产物**：`flutter build apk --debug` 成功编译内嵌 `libZeroTierOneJNI.so` 的 APK。
- **MuMu 模拟器（`127.0.0.1:7555`）端到端实测**：
  - 安装启动 `com.zerotier.one.flutter/.MainActivity` 零崩溃（`Fatal errors count: 0`）。
  - 原生 `libZeroTierOneJNI.so` 生成真实 10 位节点 ID `614d517610` 并持久化至 `files/zt_flutter_state.json`。
  - 验证平板宽屏布局与运行平台解耦：加入网络页显示安卓「扫码」入口，保存网络 `8056c2e21c000001` 并展开右侧详情面板（含二维码与快捷磁贴入口）。
  - 遍历节点（在线 / Moon / Planet）与设置 → 外观页，验证 `Material You` 与三档液态玻璃切换（切换至「极致」并确认持久化 `"liquidGlassMode":"ultra"`）。

### 实机渲染截图

| Android 网络主页 | Android 加入网络页 | MuMu 模拟器桌面图标 |
| :---: | :---: | :---: |
| ![Android 网络主页](./screenshots/android_networks_home.png) | ![Android 加入网络页](./screenshots/android_join_network.png) | ![MuMu 桌面图标](./screenshots/mumu_launcher_icon.png) |
