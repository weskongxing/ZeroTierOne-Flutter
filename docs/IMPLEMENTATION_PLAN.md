# ZeroTierOne-Flutter (`v0.0.1`) 跨平台架构与实施计划

## 目标与背景

将 `ZeroTierOne-MD3E` 基于 **Flutter** 重构为跨平台客户端 **`ZeroTierOne-Flutter`**（初版版本号 `0.0.1+1`，Android 包名 `com.zerotier.one.flutter`）：

1. **功能与页面布局全量迁移**：完整保留 `ZeroTierOne-MD3E` 的「网络 / 节点（在线节点 · Moon · Planet） / 设置」三大主页面、加入网络页、网络详情页（支持宽屏左右主从双栏）、快捷开关管理页（Android）、关于与开源许可页，以及简体中文 / 繁體中文 / English / 跟随系统多语言切换与原版自适应软件图标。
2. **Material You + FlClash (`prism_ui`) 液态玻璃 + 可扩展 UI 风格引擎**：
   - 原版五风格仅保留 **Material You** 视觉与莫奈动态取色，同时设计可扩展 `UiStyleEngine` / `UiStyleRegistry` 接口以供后续平滑接入新 UI 风格。
   - 引入 FlClash 所使用的液态玻璃 UI 库 `prism_ui`（`packages/prism_ui`），统一实现悬浮底栏（`NavigationDock`）与停靠底栏（`NavigationBar`）切换、液态玻璃三档模式（`关闭 / 标准 / 极致`）带小屏实时预览切换，以及顶栏按钮组、开关/滑块折射透镜（`LensGlass`）、弹出菜单、对话框、横幅提示等多控件液态玻璃效果。
3. **PC 端与移动端逻辑及代码严格分仓维护**：
   - **Android 端 (`lib/platform/android/` + `android/`)**：完整保留 `ZeroTierOne-MD3E` 全部原生特性——内置 16KB 页对齐且含授权秒连补丁的 `libZeroTierOneJNI.so`、`ZeroTierVpnService` L2/L3 虚拟以太网隧道、8 个独立系统控制中心（Quick Settings）磁贴一键热切、最近任务隐藏后台卡片、后台保活/耗电管理跳转、允许使用移动数据开关、网络二维码生成及相机/相册扫码加入。
   - **PC 端 (`lib/platform/desktop/` + `native/zerotier_core/` + `windows/` / `macos/` / `linux/`)**：摒弃官方 ZeroTier 常驻系统服务的残留设计，参考 `Frpc-WinUI` 采用**客户端托管下属运行核心进程 (`zerotier-core`)** 架构，配合 Windows **Wintun** / macOS **utun** / Linux **tun** 建立自包含虚拟网卡；通过 **Windows 作业对象 (`JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`) + 核心内建父进程句柄/IPC 断连守护** 双重机制，确保退出或强杀客户端时彻底清理虚拟网卡、路由与核心进程，零后台残留。并在「设置 → 后台」分块提供**开机自启动、启动时静默隐藏到托盘、关闭窗口最小化到托盘、客户端启动后自动运行、默认运行网络**配置及完整系统托盘交互。

```mermaid
flowchart TB
    subgraph UI["UI 与风格抽象层 (lib/ui/)"]
        StyleRegistry["UiStyleRegistry & UiStyleEngine 接口\n(当前内置: MaterialYouUiStyleEngine)"]
        PrismGlass["prism_ui 液态玻璃引擎\nLiquidGlassScope (None / Standard / Ultra)\nNavigationDock · LensGlass Switch/Slider · Alert · Menu"]
        ShellRouter{"平台交互外壳分发"}
        MobileShell["移动端外壳 (lib/ui/shell/mobile_shell.dart)\n悬浮液态玻璃底栏 / 停靠底栏 · 滑动/渐隐切换 · 相机扫码"]
        DesktopShell["桌面端外壳 (lib/ui/shell/desktop_shell.dart)\n桌面侧边栏 NavigationSidebar · 双栏主从详情 · 图片/剪贴板二维码识别"]
    end

    subgraph Domain["共享领域与状态层 (lib/core/ & lib/data/ & lib/providers/)"]
        Store["ZeroTierStore 原子持久化\nzt_flutter_state.json · moons.d/ · planet.custom · identity.*"]
        Providers["Riverpod 状态编排\n网络管理 · 实时遥测 · Moon/Planet · 外观与多语言"]
        EnginePort["ZeroTierEngine 抽象接口"]
    end

    subgraph AndroidImpl["Android 平台实现 (lib/platform/android/ & android/)"]
        MethodBridge["MethodChannel / EventChannel"]
        VpnSvc["ZeroTierVpnService + TunTapAdapter (L2<->L3)"]
        JniCore["libZeroTierOneJNI.so (ZeroTier 1.12.2 + 秒连补丁)"]
        AndroidSys["8 槽位 Quick Settings 磁贴 · 隐藏后台 · 电池保活 · 移动数据门控"]
    end

    subgraph DesktopImpl["PC 桌面平台实现 (lib/platform/desktop/ & native/zerotier_core/)"]
        Supervisor["DesktopCoreSupervisor + Windows CoreJob (KillOnJobClose)"]
        ChildCore["下属子进程 zerotier-core(.exe)\nZeroTier 1.12.2 C++ Node + L2/L3 TunTapBridge + 父进程存活守护"]
        VirtualNic["Windows Wintun (wintun.dll) / macOS utun / Linux /dev/net/tun"]
        DesktopSys["开机自启 · 系统托盘 & 快捷切网菜单 · 静默启动 · 自动运行 & 默认运行网络"]
    end

    StyleRegistry --> PrismGlass --> ShellRouter
    ShellRouter -->|Android| MobileShell
    ShellRouter -->|Windows / macOS / Linux| DesktopShell
    MobileShell --> Providers
    DesktopShell --> Providers
    Providers --> Store
    Providers --> EnginePort
    EnginePort -->|Android| MethodBridge --> VpnSvc --> JniCore
    MethodBridge --> AndroidSys
    EnginePort -->|Desktop| Supervisor -->|Loopback NDJSON| ChildCore --> VirtualNic
    DesktopShell --> DesktopSys
```

---

## 核心设计决策

### PC 端「零残留」下属核心进程
- **子进程托管（参考 `Frpc-WinUI/CoreJob.cs`）**：`zerotier-core` 仅作为客户端运行期下属子进程按需拉起，**绝不注册任何 Windows Service / systemd / launchd 守护服务**。
- **双重防残留保障**：
  1. 正常退出时向 `zerotier-core` 发送 `shutdown` 指令，核心卸载受管路由与 DNS、关闭 Wintun/`utun`/`tun` 句柄、释放 `ZT_Node` 后退出；
  2. 异常崩溃或强杀客户端时，由 Windows 非继承 Job Object（`JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE = 0x2000`）内核级兜底回收，同时核心内部父进程看门狗（`WaitForSingleObject(hParent, INFINITE)` / `kill(parentPid, 0)` + IPC EOF）主动清理并自毁退出。

### PC 端自动运行与「默认运行网络」优先级规则
当开启「客户端启动后自动运行」且已加入至少一个网络时，启动后按以下优先级解析目标网络（由 `ZeroTierStore.resolveAutoRunTargetNetwork()` 实现）：
1. 若设置了**默认运行网络 (`defaultAutoRunNetworkIdHex`)** 且该网络仍在已加入列表中，连接该默认网络；
2. 否则回退连接 `lastConnectedAt` 最新的**上次连接网络**；
3. 若从未连接过任何网络，回退连接列表中的**第一个网络**。
4. 删除原默认运行网络时自动清空 `defaultAutoRunNetworkIdHex`，平滑回退至规则 2/3。
