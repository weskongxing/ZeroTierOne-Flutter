// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get predictiveBack => '预见式返回手势';

  @override
  String get appName => 'ZeroTier One';

  @override
  String get tabNetworks => '网络';

  @override
  String get tabPeers => '节点';

  @override
  String get tabSettings => '设置';

  @override
  String get ok => '确认';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get back => '返回';

  @override
  String get save => '保存';

  @override
  String get add => '添加';

  @override
  String get edit => '编辑';

  @override
  String get delete => '删除';

  @override
  String get remove => '移除';

  @override
  String get reset => '重置';

  @override
  String get copy => '复制';

  @override
  String get cut => '剪切';

  @override
  String get paste => '粘贴';

  @override
  String get selectAll => '全选';

  @override
  String get select => '选择';

  @override
  String get search => '搜索';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get noSearchResults => '无搜索结果';

  @override
  String get more => '更多';

  @override
  String get sort => '排序';

  @override
  String get submit => '提交';

  @override
  String get dialog => '对话框';

  @override
  String get showMore => '展开更多';

  @override
  String get showLess => '收起';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get about => '关于';

  @override
  String get exit => '退出';

  @override
  String get appearance => '外观';

  @override
  String get appearanceDesc => '主题风格、液态玻璃与导航设置';

  @override
  String get languageTitle => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get quickTilesTitle => '快捷开关';

  @override
  String quickTilesSummary(int enabled, int max) {
    return '已启用 $enabled / $max 个控制中心磁贴';
  }

  @override
  String get sectionApp => '应用';

  @override
  String get sectionNetworkSettings => '网络设置';

  @override
  String get sectionBackground => '后台';

  @override
  String get sectionOther => '其他';

  @override
  String get localNodeLabel => '本机 ZeroTier 节点';

  @override
  String get waitingGenerate => '等待生成...';

  @override
  String copiedNodeId(String id) {
    return '已复制 Node ID: $id';
  }

  @override
  String settingsNodeMeta(String coreVersion, String state, int count) {
    return '内核 v$coreVersion · $state · 已加入 $count 个网络';
  }

  @override
  String get vpnConnected => 'VPN 已连接';

  @override
  String get vpnConnecting => '正在连接';

  @override
  String get vpnError => '连接异常';

  @override
  String get vpnDisconnected => '未连接';

  @override
  String get useCellularTitle => '允许使用移动数据';

  @override
  String get useCellularDesc => '允许在蜂窝网络下维持 ZeroTier 隧道连接';

  @override
  String get disableIpv6Title => '禁用虚拟接口 IPv6';

  @override
  String get disableIpv6Desc => '仅为 ZeroTier 虚拟网卡分配和路由 IPv4 流量';

  @override
  String get disableConnCheckTitle => '禁用网络连通性检测';

  @override
  String get disableConnCheckDesc => '尝试连接 ZeroTier 前不检查网络连通状态';

  @override
  String get resetIdentityTitle => '重置节点身份';

  @override
  String get resetIdentityDesc => '清除本地公私钥文件并重新生成新的 10 位 Node ID';

  @override
  String get resetIdentityDialogMsg =>
      '重置将删除当前设备的 identity.public 与 identity.secret，并生成全新的 10 位 Node ID。所有私有网络都需要重新授权此新节点。确定继续吗？';

  @override
  String get resetIdentityConfirm => '确认重置';

  @override
  String get hideRecentsTitle => '隐藏后台卡片';

  @override
  String get hideRecentsDesc => '在系统最近任务列表中隐藏本应用卡片';

  @override
  String get keepAliveTitle => '后台保活设置';

  @override
  String get keepAliveDescIgnoring => '当前已忽略电池优化，点击前往耗电管理调整后台权限';

  @override
  String get keepAliveDescDefault => '跳转至系统耗电管理';

  @override
  String get desktopAutostartTitle => '开机自启动';

  @override
  String get desktopAutostartDesc => '登录系统后自动启动 ZeroTier One 客户端';

  @override
  String get desktopSilentLaunchTitle => '启动时静默隐藏到托盘';

  @override
  String get desktopSilentLaunchDesc => '客户端启动时不弹出主窗口，直接驻留系统托盘';

  @override
  String get desktopMinimizeToTrayTitle => '关闭主窗口时最小化到托盘';

  @override
  String get desktopMinimizeToTrayDesc => '点击窗口关闭按钮时隐藏到托盘，彻底退出请使用托盘菜单';

  @override
  String get desktopAutoRunTitle => '客户端启动后自动运行';

  @override
  String get desktopAutoRunDesc => '打开客户端后自动连接默认运行网络或上次连接的网络';

  @override
  String get desktopDefaultNetworkTitle => '默认运行网络';

  @override
  String get desktopDefaultNetworkAuto => '未设置';

  @override
  String get desktopDefaultNetworkDesc => '启用「启动后自动运行」时优先连接此网络';

  @override
  String get desktopSetAsDefaultNetwork => '设为默认运行网络';

  @override
  String get desktopSetAsDefaultNetworkDesc => '客户端启动后自动运行时将优先连接此网络';

  @override
  String get tagDefaultAutoRun => '默认自动运行';

  @override
  String get trayShowWindow => '显示主窗口';

  @override
  String get trayConnect => '连接网络';

  @override
  String get trayDisconnect => '断开连接';

  @override
  String get traySwitchNetwork => '切换网络';

  @override
  String get trayAutostart => '开机自启动';

  @override
  String get trayExit => '彻底退出';

  @override
  String aboutRowDesc(String version) {
    return '版本 $version · 开源许可';
  }

  @override
  String get aboutAttributionTitle => '上游与开源声明';

  @override
  String get aboutAttributionBody =>
      '内置 ZeroTier One 原生 C++ 内核（v1.12.2），融合 FlClash 的 prism_ui 液态玻璃设计体系与 Material You 动态色彩，遵循 GPL-3.0 开源协议。';

  @override
  String get openSourceLicenses => '开源许可';

  @override
  String coreVersionLabel(String version) {
    return 'ZeroTier 内核版本 $version';
  }

  @override
  String appVersionLabel(String version) {
    return '版本 $version';
  }

  @override
  String nodePrefix(String id) {
    return '节点 $id';
  }

  @override
  String get nodeInitializing => '正在初始化节点';

  @override
  String get stateOnline => '在线';

  @override
  String get stateConnecting => '连接中';

  @override
  String get stateError => '异常';

  @override
  String get stateReady => '就绪';

  @override
  String get stateOffline => '离线';

  @override
  String get networksEmptyMsg => '尚未加入任何 ZeroTier 网络\n点击上方按钮输入 16 位 Network ID';

  @override
  String joinedNetworksHeader(int count) {
    return '已加入的网络 ($count)';
  }

  @override
  String get detailPlaceholderTitle => '网络详情';

  @override
  String get detailPlaceholderDesc =>
      '加入并选择左侧任意 ZeroTier 网络后，此处将实时展示分配 IP、虚拟 MAC、托管路由表与自定义 DNS';

  @override
  String get heroConnected => 'VPN 隧道已连接';

  @override
  String get heroConnecting => '正在握手与建立隧道...';

  @override
  String get heroError => '连接异常';

  @override
  String get heroDisconnected => '未连接任何网络';

  @override
  String get localNodeId => '本机 Node ID';

  @override
  String get copyId => '复制 ID';

  @override
  String peersCountMeta(int count) {
    return '在线节点 $count';
  }

  @override
  String get planetCustom => '自定义 Planet';

  @override
  String get planetOfficial => '官方 Planet';

  @override
  String get joinNetwork => '加入网络';

  @override
  String get disconnect => '断开连接';

  @override
  String get connectingEllipsis => '正在连接...';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '未连接';

  @override
  String get tagDefaultRoute => '默认路由';

  @override
  String get tagNetworkDns => '网络 DNS';

  @override
  String get tagCustomDns => '自定义 DNS';

  @override
  String tagQuickTile(int slot) {
    return '快捷磁贴 #$slot';
  }

  @override
  String get statusOk => 'OK · 已授权';

  @override
  String get statusRequestingConfig => '正在请求配置';

  @override
  String get statusAccessDenied => '待管理员授权';

  @override
  String get statusNotFound => '网络不存在';

  @override
  String get statusPortError => '端口错误';

  @override
  String get statusClientTooOld => '客户端版本过旧';

  @override
  String get statusAuthRequired => '需要身份验证';

  @override
  String get statusUnknown => '未知状态';

  @override
  String get networkIdHint => '16 位十六进制网络 ID';

  @override
  String get pasteFromClipboard => '从剪贴板粘贴';

  @override
  String get clipboardNoHex => '剪贴板中未找到十六进制内容';

  @override
  String get scanQrShort => '扫码加入';

  @override
  String get scanQrImageShort => '识别图片';

  @override
  String get scanQrFromClipboard => '剪贴板二维码';

  @override
  String get scanQrCode => '扫描网络二维码';

  @override
  String get qrScanHint => '将 ZeroTier 网络二维码置于框内';

  @override
  String get qrPickFromGallery => '从相册选择二维码';

  @override
  String get qrToggleFlash => '手电筒';

  @override
  String get qrInvalidNetworkId => '未识别到有效的 16 位 ZeroTier 网络 ID';

  @override
  String get qrNotFoundInImage => '图片中未检测到二维码';

  @override
  String get qrNoImageInClipboard => '剪贴板中未检测到图片';

  @override
  String qrScannedId(String id) {
    return '已识别网络 ID: $id';
  }

  @override
  String get sectionConnectRoute => '连接与路由';

  @override
  String get connectImmediatelyTitle => '加入后立即连接';

  @override
  String get connectImmediatelyDesc => '保存网络后立刻启动 ZeroTier 隧道连接';

  @override
  String get defaultRouteTitle => '全局路由';

  @override
  String get defaultRouteDesc => '将所有默认出口流量转发至 ZeroTier 托管默认路由';

  @override
  String get sectionDns => 'DNS 设置';

  @override
  String get dnsModeTitle => 'DNS 模式';

  @override
  String get dnsModeDesc => '选择该虚拟网络的域名解析方式';

  @override
  String get dnsModeNone => '不使用 ZeroTier DNS';

  @override
  String get networkDnsUnavailable => '此网络未下发 DNS 服务器，macOS 将继续使用现有 DNS。';

  @override
  String get dnsModeNetwork => '使用网络下发 DNS';

  @override
  String get dnsModeCustom => '自定义 DNS 服务器';

  @override
  String get customDnsTitle => '自定义 DNS 服务器';

  @override
  String get dnsV4Primary => '首选 IPv4 DNS';

  @override
  String get dnsV4SecondaryOpt => '备用 IPv4 DNS（可选）';

  @override
  String get dnsV6PrimaryOpt => '首选 IPv6 DNS（可选）';

  @override
  String get dnsV6SecondaryOpt => '备用 IPv6 DNS（可选）';

  @override
  String get joinAndConnect => '加入并连接';

  @override
  String get saveNetwork => '保存网络';

  @override
  String get networkDetailTitle => '网络详情';

  @override
  String get deleteNetwork => '删除网络';

  @override
  String deleteNetworkConfirmMsg(String name) {
    return '确定删除网络「$name」吗？如果绑定了控制中心快捷开关，对应磁贴槽位也会一并释放。';
  }

  @override
  String get networkNotExist => '该网络已不存在';

  @override
  String copiedLabelValue(String label, String value) {
    return '已复制 $label: $value';
  }

  @override
  String detailStatusConnected(String status) {
    return '当前已连接 · $status';
  }

  @override
  String get detailStatusConnecting => '正在建立隧道连接...';

  @override
  String get detailStatusOtherActive => '当前已连接其他网络，点击下方按钮将自动切换至此网络';

  @override
  String get detailStatusDisconnected => '当前未连接';

  @override
  String get switchToNetwork => '切换至此网络';

  @override
  String get connectNetwork => '连接网络';

  @override
  String get sectionTelemetry => '实时网络遥测';

  @override
  String get telemetryStatus => '连接状态';

  @override
  String get telemetryType => '网络类型';

  @override
  String get telemetryMac => '虚拟 MAC 地址';

  @override
  String get telemetryMtuFlags => 'MTU / 广播 / 桥接';

  @override
  String telemetryMtuSummary(int mtu, String broadcast, String bridge) {
    return 'MTU $mtu · 广播$broadcast · 桥接$bridge';
  }

  @override
  String get enabled => '已启用';

  @override
  String get disabled => '已禁用';

  @override
  String get telemetryAssignedIp => '分配的虚拟 IP';

  @override
  String get waitingControllerIp => '等待控制器分配';

  @override
  String telemetryRoutes(int count) {
    return '托管路由表 ($count)';
  }

  @override
  String get noManagedRoutes => '无托管路由';

  @override
  String get telemetryNetworkDns => '网络下发 DNS';

  @override
  String dnsSearchDomain(String domain) {
    return '搜索域：$domain';
  }

  @override
  String get sectionNetworkConfig => '网络配置';

  @override
  String get defaultRouteDetailDesc => '经由 ZeroTier 托管的 0.0.0.0/0 出口转发流量';

  @override
  String get dnsResolveMode => 'DNS 解析模式';

  @override
  String get saveNetworkConfig => '保存网络配置';

  @override
  String tileBoundSlot(int slot) {
    return '已绑定磁贴槽位 #$slot';
  }

  @override
  String get tileBoundDesc => '点击请求添加到系统下拉控制中心';

  @override
  String get tileCreateTitle => '为此网络创建快捷开关磁贴';

  @override
  String get tileCreateDesc => '分配一个独立的控制中心磁贴槽位';

  @override
  String get sectionQrCode => '网络二维码';

  @override
  String get qrCodeDesc => '使用 ZeroTier One 扫描即可快速加入此网络';

  @override
  String get refreshPeers => '刷新节点';

  @override
  String get peersSubtabOnline => '在线节点';

  @override
  String get filterAll => '全部';

  @override
  String get peersEmptyNoActive =>
      '当前未发现活跃节点\n连接任意 ZeroTier 网络后将实时显示 Planet / Moon / Leaf 节点与延迟';

  @override
  String get peersEmptyFiltered => '当前筛选条件下无匹配节点';

  @override
  String copiedPeerAddr(String addr) {
    return '已复制节点地址: $addr';
  }

  @override
  String get moonRelayTitle => 'Moon 中继服务器';

  @override
  String get moonRelayDesc =>
      '通过手动输入 10 位 World ID / Seed，或导入自建服务器生成的 .moon 配置文件，加速内网打洞与中继连通性';

  @override
  String get moonAddManual => '手动添加 ID';

  @override
  String get moonImportFile => '导入 .moon';

  @override
  String get moonEmpty => '尚未接入任何 Moon 服务器';

  @override
  String get moonSourceFile => '来源：.moon 本地文件';

  @override
  String get moonSourceManual => '来源：手动 Orbit';

  @override
  String get moonDialogTitle => '添加 Moon';

  @override
  String get moonWorldIdLabel => 'World ID（10 位十六进制）';

  @override
  String get moonWorldIdHint => '例如 1a2b3c4d5e';

  @override
  String get moonSeedLabel => 'Seed 节点 ID（留空默认同 World ID）';

  @override
  String get moonSeedHint => '可选，10 位十六进制';

  @override
  String get moonRemarkLabel => '备注名称（可选）';

  @override
  String get moonRemarkHint => '例如 华东中继 Moon';

  @override
  String get moonRemoveTitle => '移除 Moon';

  @override
  String moonRemoveMsg(String id) {
    return '确定断开并移除 Moon $id 吗？';
  }

  @override
  String get planetConfigSection => 'Planet 配置';

  @override
  String get planetUseCustom => '使用自定义 Planet';

  @override
  String get planetCustomEnabledFallback => '已启用本地自定义 planet 文件';

  @override
  String get planetOfficialDesc => '当前使用 ZeroTier 官方默认 Planet';

  @override
  String get planetImportLocal => '从本地文件导入 Planet';

  @override
  String get planetImportLocalDesc => '选择自定义 planet 二进制文件';

  @override
  String get planetDownloadUrl => '从 URL 下载自定义 Planet';

  @override
  String get planetDownloadUrlDesc => '输入 http:// 或 https:// 链接直接拉取并应用';

  @override
  String get planetTipTitle => '自定义 Planet 说明';

  @override
  String get planetTipDesc =>
      '切换或更新自定义 Planet 文件后，客户端会自动重载原生 ZeroTier 节点。若您使用私有 Planet，请确保控制器与本机使用同一份 planet 配置。';

  @override
  String get planetUrlDialogTitle => '从 URL 下载 Planet';

  @override
  String get downloadAndEnable => '下载并启用';

  @override
  String get planetUrlLabel => 'Planet 下载地址';

  @override
  String get latencyMeasuring => '测量中';

  @override
  String get pathDirect => '直连路径';

  @override
  String get pathRelay => '中继路径';

  @override
  String pathCount(int count) {
    return '($count 条路径)';
  }

  @override
  String tilesSubtitle(int enabled, int max) {
    return '已启用 $enabled / $max 个槽位';
  }

  @override
  String get tilesIntroTitle => '多网络控制中心快捷切换';

  @override
  String tilesIntroDesc(int max) {
    return '最多可为 $max 个 ZeroTier 网络分别创建独立的系统控制中心磁贴';
  }

  @override
  String get tilesCreateNew => '新建快捷开关';

  @override
  String get tilesEmptyNoNet => '还没有可用的网络\n先加入一个 ZeroTier 网络，再为它绑定控制中心磁贴';

  @override
  String get tilesEmptyNone => '尚未创建任何控制中心快捷开关\n点击上方按钮即可为网络绑定独立磁贴';

  @override
  String get tilesGoJoin => '去加入网络';

  @override
  String tilesSlotHeader(int slot, String label) {
    return '槽位 #$slot · $label';
  }

  @override
  String get tilesSlotActive => '当前处于活跃连接状态';

  @override
  String get tilesSlotStandby => '待机中（点击磁贴立即连接或切换）';

  @override
  String get tilesAddToQs => '添加到系统控制中心';

  @override
  String get tilesBindDialogTitle => '绑定控制中心快捷开关';

  @override
  String get tilesBindConfirm => '绑定并添加到控制中心';

  @override
  String get tilesSelectNetwork => '选择要绑定的网络';

  @override
  String get tilesLabelOptional => '磁贴显示名称（可选）';

  @override
  String get tilesLabelHint => '例如 家庭内网 / 办公室';

  @override
  String get tilesRenameTitle => '修改磁贴名称';

  @override
  String get tilesRenameLabel => '快捷开关名称';

  @override
  String get tilesRenameHint => '留空则使用网络名称';

  @override
  String get tilesRemoveTitle => '移除快捷开关';

  @override
  String tilesRemoveMsg(int slot) {
    return '确定停用并移除槽位 #$slot 的快捷开关吗？该网络本身不会被删除。';
  }

  @override
  String get uiStyleTitle => 'UI 风格';

  @override
  String get uiStyleMaterialYou => 'Material You';

  @override
  String get uiStyleDesc => '支持扩展的风格引擎（当前：Material You）';

  @override
  String get themeMode => '主题模式';

  @override
  String get themeAuto => '自动';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get pureBlackMode => '纯黑模式';

  @override
  String get standard => '标准';

  @override
  String get pureBlack => '纯黑';

  @override
  String get themeColor => '主题色彩';

  @override
  String get followSystemColor => '系统动态取色';

  @override
  String get colorStyle => '配色风格';

  @override
  String get colorStyleVivid => '鲜艳';

  @override
  String get colorStyleTinted => '浸染';

  @override
  String get colorStyleSoft => '柔和';

  @override
  String get colorStyleMonochrome => '单色';

  @override
  String get colorGrid => '网格';

  @override
  String get colorSpectrum => '光谱';

  @override
  String get colorHue => '色相';

  @override
  String get colorSaturation => '饱和度';

  @override
  String get colorBrightness => '亮度';

  @override
  String get colorSliders => '滑块';

  @override
  String get systemAccent => '系统强调色';

  @override
  String get pinWindow => '置顶';

  @override
  String get unpinWindow => '取消置顶';

  @override
  String get customColorTitle => '自定义颜色';

  @override
  String get hexColorHint => '例如 #386A20';

  @override
  String get navigationBarStyle => '底栏';

  @override
  String get floating => '悬浮';

  @override
  String get docked => '固定';

  @override
  String get tabAnimation => '标签切换动画';

  @override
  String get slide => '滑动';

  @override
  String get fade => '渐隐';

  @override
  String get liquidGlass => '液态玻璃';

  @override
  String get none => '关闭';

  @override
  String get ultra => '极致';

  @override
  String get fontScale => '字体缩放';

  @override
  String get fontScaleFollowSystem => '跟随系统';

  @override
  String get msgInvalidNetworkId => '请输入合法的 16 位十六进制 Network ID';

  @override
  String get msgDnsEmpty => '自定义 DNS 模式下请至少填写一个 DNS 服务器地址';

  @override
  String get msgInvalidIpv4Dns => '存在无效的 IPv4 DNS 地址';

  @override
  String get msgInvalidIpv6Dns => '存在无效的 IPv6 DNS 地址';

  @override
  String msgNetworkSaved(String id) {
    return '已保存网络 $id';
  }

  @override
  String get msgConfigReapplied => '网络配置已更新并重新应用到当前隧道';

  @override
  String get msgConfigSaved => '网络配置已保存';

  @override
  String get msgNetworkDeleted => '已删除网络';

  @override
  String get msgRefreshingPeers => '正在刷新节点与路径状态';

  @override
  String get msgInvalidMoonId => '请输入合法的 10 位十六进制 Moon World ID / Seed';

  @override
  String msgMoonAdded(String id) {
    return '已添加 Moon $id';
  }

  @override
  String msgMoonImported(String id) {
    return '已导入并接入 Moon $id';
  }

  @override
  String msgMoonRemoved(String id) {
    return '已移除 Moon $id';
  }

  @override
  String get msgPlanetImported => '已导入自定义 Planet 文件，重连或自动重载后生效';

  @override
  String get msgPlanetUrlInvalid => '请输入以 http:// 或 https:// 开头的 Planet 下载链接';

  @override
  String get msgPlanetDownloaded => '自定义 Planet 下载成功并已启用';

  @override
  String get msgPlanetMissing => '尚未导入自定义 Planet 文件，请先选择文件或通过 URL 下载';

  @override
  String get msgPlanetSwitchedCustom => '已切换至自定义 Planet';

  @override
  String get msgPlanetSwitchedOfficial => '已恢复官方默认 Planet';

  @override
  String get msgIdentityReset => '节点身份密钥已重置，正在重新生成 Node ID';

  @override
  String get msgRecentsHidden => '已隐藏后台最近任务卡片';

  @override
  String get msgRecentsShown => '已恢复显示后台最近任务卡片';

  @override
  String get msgCellularEnabled => '已允许在移动数据网络下运行 ZeroTier';

  @override
  String get msgCellularDisabled => '已限制仅在非计费网络下运行';

  @override
  String get msgIpv6Disabled => '已禁用 ZeroTier 虚拟接口 IPv6';

  @override
  String get msgIpv6Enabled => '已启用 ZeroTier 虚拟接口 IPv6';

  @override
  String get msgConnCheckDisabled => '已禁用连接前网络连通性检测';

  @override
  String get msgConnCheckEnabled => '已启用连接前网络连通性检测';

  @override
  String get msgAutostartEnabled => '已开启开机自启动';

  @override
  String get msgAutostartDisabled => '已关闭开机自启动';

  @override
  String get msgDefaultNetworkUpdated => '已更新默认运行网络';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get predictiveBack => '預測式返回手勢';

  @override
  String get appName => 'ZeroTier One';

  @override
  String get tabNetworks => '網路';

  @override
  String get tabPeers => '節點';

  @override
  String get tabSettings => '設定';

  @override
  String get ok => '確認';

  @override
  String get cancel => '取消';

  @override
  String get close => '關閉';

  @override
  String get back => '返回';

  @override
  String get save => '儲存';

  @override
  String get add => '新增';

  @override
  String get edit => '編輯';

  @override
  String get delete => '刪除';

  @override
  String get remove => '移除';

  @override
  String get reset => '重設';

  @override
  String get copy => '複製';

  @override
  String get cut => '剪下';

  @override
  String get paste => '貼上';

  @override
  String get selectAll => '全選';

  @override
  String get select => '選擇';

  @override
  String get search => '搜尋';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get noSearchResults => '無搜尋結果';

  @override
  String get more => '更多';

  @override
  String get sort => '排序';

  @override
  String get submit => '送出';

  @override
  String get dialog => '對話框';

  @override
  String get showMore => '展開更多';

  @override
  String get showLess => '收合';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get about => '關於';

  @override
  String get exit => '退出';

  @override
  String get appearance => '外觀';

  @override
  String get appearanceDesc => '主題風格、液態玻璃與導覽設定';

  @override
  String get languageTitle => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get quickTilesTitle => '快速設定磚';

  @override
  String quickTilesSummary(int enabled, int max) {
    return '已啟用 $enabled / $max 個控制中心磁磚';
  }

  @override
  String get sectionApp => '應用程式';

  @override
  String get sectionNetworkSettings => '網路設定';

  @override
  String get sectionBackground => '背景';

  @override
  String get sectionOther => '其他';

  @override
  String get localNodeLabel => '本機 ZeroTier 節點';

  @override
  String get waitingGenerate => '等待產生...';

  @override
  String copiedNodeId(String id) {
    return '已複製 Node ID: $id';
  }

  @override
  String settingsNodeMeta(String coreVersion, String state, int count) {
    return '核心 v$coreVersion · $state · 已加入 $count 個網路';
  }

  @override
  String get vpnConnected => 'VPN 已連線';

  @override
  String get vpnConnecting => '正在連線';

  @override
  String get vpnError => '連線異常';

  @override
  String get vpnDisconnected => '未連線';

  @override
  String get useCellularTitle => '允許使用行動數據';

  @override
  String get useCellularDesc => '允許在行動網路下維持 ZeroTier 通道連線';

  @override
  String get disableIpv6Title => '停用虛擬介面 IPv6';

  @override
  String get disableIpv6Desc => '僅為 ZeroTier 虛擬網卡分配與路由 IPv4 流量';

  @override
  String get disableConnCheckTitle => '停用網路連線偵測';

  @override
  String get disableConnCheckDesc => '嘗試連線 ZeroTier 前不檢查網路連通狀態';

  @override
  String get resetIdentityTitle => '重設節點身分';

  @override
  String get resetIdentityDesc => '清除本機金鑰檔案並重新產生新的 10 位 Node ID';

  @override
  String get resetIdentityDialogMsg =>
      '重設將刪除目前裝置的 identity.public 與 identity.secret，並產生全新的 10 位 Node ID。所有私有網路皆需重新授權此新節點。確定繼續嗎？';

  @override
  String get resetIdentityConfirm => '確認重設';

  @override
  String get hideRecentsTitle => '隱藏背景卡片';

  @override
  String get hideRecentsDesc => '在系統最近應用程式清單中隱藏本應用卡片';

  @override
  String get keepAliveTitle => '背景保活設定';

  @override
  String get keepAliveDescIgnoring => '目前已忽略電池最佳化，點擊前往耗電管理調整背景權限';

  @override
  String get keepAliveDescDefault => '跳轉至系統耗電管理';

  @override
  String get desktopAutostartTitle => '開機自動啟動';

  @override
  String get desktopAutostartDesc => '登入系統後自動啟動 ZeroTier One 用戶端';

  @override
  String get desktopSilentLaunchTitle => '啟動時靜默隱藏至系統匣';

  @override
  String get desktopSilentLaunchDesc => '用戶端啟動時不彈出主視窗，直接常駐系統匣';

  @override
  String get desktopMinimizeToTrayTitle => '關閉主視窗時最小化至系統匣';

  @override
  String get desktopMinimizeToTrayDesc => '點擊關閉按鈕時隱藏至系統匣，徹底退出請使用系統匣選單';

  @override
  String get desktopAutoRunTitle => '用戶端啟動後自動執行';

  @override
  String get desktopAutoRunDesc => '開啟用戶端後自動連線預設執行網路或上次連線的網路';

  @override
  String get desktopDefaultNetworkTitle => '預設執行網路';

  @override
  String get desktopDefaultNetworkAuto => '未設定';

  @override
  String get desktopDefaultNetworkDesc => '啟用「啟動後自動執行」時優先連線此網路';

  @override
  String get desktopSetAsDefaultNetwork => '設為預設執行網路';

  @override
  String get desktopSetAsDefaultNetworkDesc => '用戶端啟動後自動執行時將優先連線此網路';

  @override
  String get tagDefaultAutoRun => '預設自動執行';

  @override
  String get trayShowWindow => '顯示主視窗';

  @override
  String get trayConnect => '連線網路';

  @override
  String get trayDisconnect => '中斷連線';

  @override
  String get traySwitchNetwork => '切換網路';

  @override
  String get trayAutostart => '開機自動啟動';

  @override
  String get trayExit => '徹底退出';

  @override
  String aboutRowDesc(String version) {
    return '版本 $version · 開源授權';
  }

  @override
  String get aboutAttributionTitle => '上游與開源聲明';

  @override
  String get aboutAttributionBody =>
      '內建 ZeroTier One 原生 C++ 核心（v1.12.2），結合 FlClash 的 prism_ui 液態玻璃設計體系與 Material You 動態色彩，遵循 GPL-3.0 授權。';

  @override
  String get openSourceLicenses => '開源授權';

  @override
  String coreVersionLabel(String version) {
    return 'ZeroTier 核心版本 $version';
  }

  @override
  String appVersionLabel(String version) {
    return '版本 $version';
  }

  @override
  String nodePrefix(String id) {
    return '節點 $id';
  }

  @override
  String get nodeInitializing => '正在初始化節點';

  @override
  String get stateOnline => '線上';

  @override
  String get stateConnecting => '連線中';

  @override
  String get stateError => '異常';

  @override
  String get stateReady => '就緒';

  @override
  String get stateOffline => '離線';

  @override
  String get networksEmptyMsg => '尚未加入任何 ZeroTier 網路\n點擊上方按鈕輸入 16 位 Network ID';

  @override
  String joinedNetworksHeader(int count) {
    return '已加入的網路 ($count)';
  }

  @override
  String get detailPlaceholderTitle => '網路詳情';

  @override
  String get detailPlaceholderDesc =>
      '加入並選擇左側任意 ZeroTier 網路後，此處將即時顯示分配 IP、虛擬 MAC、託管路由表與自訂 DNS';

  @override
  String get heroConnected => 'VPN 通道已連線';

  @override
  String get heroConnecting => '正在交握與建立通道...';

  @override
  String get heroError => '連線異常';

  @override
  String get heroDisconnected => '未連線任何網路';

  @override
  String get localNodeId => '本機 Node ID';

  @override
  String get copyId => '複製 ID';

  @override
  String peersCountMeta(int count) {
    return '線上節點 $count';
  }

  @override
  String get planetCustom => '自訂 Planet';

  @override
  String get planetOfficial => '官方 Planet';

  @override
  String get joinNetwork => '加入網路';

  @override
  String get disconnect => '中斷連線';

  @override
  String get connectingEllipsis => '正在連線...';

  @override
  String get connected => '已連線';

  @override
  String get disconnected => '未連線';

  @override
  String get tagDefaultRoute => '預設路由';

  @override
  String get tagNetworkDns => '網路 DNS';

  @override
  String get tagCustomDns => '自訂 DNS';

  @override
  String tagQuickTile(int slot) {
    return '快速磁磚 #$slot';
  }

  @override
  String get statusOk => 'OK · 已授權';

  @override
  String get statusRequestingConfig => '正在請求組態';

  @override
  String get statusAccessDenied => '待管理員授權';

  @override
  String get statusNotFound => '網路不存在';

  @override
  String get statusPortError => '連接埠錯誤';

  @override
  String get statusClientTooOld => '用戶端版本過舊';

  @override
  String get statusAuthRequired => '需要身分驗證';

  @override
  String get statusUnknown => '未知狀態';

  @override
  String get networkIdHint => '16 位十六進位網路 ID';

  @override
  String get pasteFromClipboard => '從剪貼簿貼上';

  @override
  String get clipboardNoHex => '剪貼簿中未找到十六進位內容';

  @override
  String get scanQrShort => '掃碼加入';

  @override
  String get scanQrImageShort => '辨識圖片';

  @override
  String get scanQrFromClipboard => '剪貼簿 QR 碼';

  @override
  String get scanQrCode => '掃描網路 QR 碼';

  @override
  String get qrScanHint => '將 ZeroTier 網路 QR 碼置於框內';

  @override
  String get qrPickFromGallery => '從相簿選擇 QR 碼';

  @override
  String get qrToggleFlash => '手電筒';

  @override
  String get qrInvalidNetworkId => '未辨識到有效的 16 位 ZeroTier 網路 ID';

  @override
  String get qrNotFoundInImage => '圖片中未偵測到 QR 碼';

  @override
  String get qrNoImageInClipboard => '剪貼簿中未偵測到圖片';

  @override
  String qrScannedId(String id) {
    return '已辨識網路 ID: $id';
  }

  @override
  String get sectionConnectRoute => '連線與路由';

  @override
  String get connectImmediatelyTitle => '加入後立即連線';

  @override
  String get connectImmediatelyDesc => '儲存網路後立刻啟動 ZeroTier 通道連線';

  @override
  String get defaultRouteTitle => '全域路由';

  @override
  String get defaultRouteDesc => '將所有預設出口流量轉送至 ZeroTier 託管預設路由';

  @override
  String get sectionDns => 'DNS 設定';

  @override
  String get dnsModeTitle => 'DNS 模式';

  @override
  String get dnsModeDesc => '選擇此虛擬網路的網域名稱解析方式';

  @override
  String get dnsModeNone => '不使用 ZeroTier DNS';

  @override
  String get networkDnsUnavailable => '此網路未下發 DNS 伺服器，macOS 將繼續使用現有 DNS。';

  @override
  String get dnsModeNetwork => '使用網路下發 DNS';

  @override
  String get dnsModeCustom => '自訂 DNS 伺服器';

  @override
  String get customDnsTitle => '自訂 DNS 伺服器';

  @override
  String get dnsV4Primary => '首選 IPv4 DNS';

  @override
  String get dnsV4SecondaryOpt => '備用 IPv4 DNS（選填）';

  @override
  String get dnsV6PrimaryOpt => '首選 IPv6 DNS（選填）';

  @override
  String get dnsV6SecondaryOpt => '備用 IPv6 DNS（選填）';

  @override
  String get joinAndConnect => '加入並連線';

  @override
  String get saveNetwork => '儲存網路';

  @override
  String get networkDetailTitle => '網路詳情';

  @override
  String get deleteNetwork => '刪除網路';

  @override
  String deleteNetworkConfirmMsg(String name) {
    return '確定刪除網路「$name」嗎？若已綁定控制中心快速設定磚，對應槽位亦會一併釋放。';
  }

  @override
  String get networkNotExist => '此網路已不存在';

  @override
  String copiedLabelValue(String label, String value) {
    return '已複製 $label: $value';
  }

  @override
  String detailStatusConnected(String status) {
    return '目前已連線 · $status';
  }

  @override
  String get detailStatusConnecting => '正在建立通道連線...';

  @override
  String get detailStatusOtherActive => '目前已連線其他網路，點擊下方按鈕將自動切換至此網路';

  @override
  String get detailStatusDisconnected => '目前未連線';

  @override
  String get switchToNetwork => '切換至此網路';

  @override
  String get connectNetwork => '連線網路';

  @override
  String get sectionTelemetry => '即時網路遙測';

  @override
  String get telemetryStatus => '連線狀態';

  @override
  String get telemetryType => '網路類型';

  @override
  String get telemetryMac => '虛擬 MAC 位址';

  @override
  String get telemetryMtuFlags => 'MTU / 廣播 / 橋接';

  @override
  String telemetryMtuSummary(int mtu, String broadcast, String bridge) {
    return 'MTU $mtu · 廣播$broadcast · 橋接$bridge';
  }

  @override
  String get enabled => '已啟用';

  @override
  String get disabled => '已停用';

  @override
  String get telemetryAssignedIp => '分配的虛擬 IP';

  @override
  String get waitingControllerIp => '等待控制器分配';

  @override
  String telemetryRoutes(int count) {
    return '託管路由表 ($count)';
  }

  @override
  String get noManagedRoutes => '無託管路由';

  @override
  String get telemetryNetworkDns => '網路下發 DNS';

  @override
  String dnsSearchDomain(String domain) {
    return '搜尋網域：$domain';
  }

  @override
  String get sectionNetworkConfig => '網路組態';

  @override
  String get defaultRouteDetailDesc => '經由 ZeroTier 託管的 0.0.0.0/0 出口轉送流量';

  @override
  String get dnsResolveMode => 'DNS 解析模式';

  @override
  String get saveNetworkConfig => '儲存網路組態';

  @override
  String tileBoundSlot(int slot) {
    return '已綁定磁磚槽位 #$slot';
  }

  @override
  String get tileBoundDesc => '點擊請求新增至系統下拉控制中心';

  @override
  String get tileCreateTitle => '為此網路建立快速設定磚';

  @override
  String get tileCreateDesc => '分配獨立的控制中心磁磚槽位';

  @override
  String get sectionQrCode => '網路 QR 碼';

  @override
  String get qrCodeDesc => '使用 ZeroTier One 掃描即可快速加入此網路';

  @override
  String get refreshPeers => '重新整理節點';

  @override
  String get peersSubtabOnline => '線上節點';

  @override
  String get filterAll => '全部';

  @override
  String get peersEmptyNoActive =>
      '目前未發現活躍節點\n連線任意 ZeroTier 網路後將即時顯示 Planet / Moon / Leaf 節點與延遲';

  @override
  String get peersEmptyFiltered => '目前篩選條件下無符合節點';

  @override
  String copiedPeerAddr(String addr) {
    return '已複製節點位址: $addr';
  }

  @override
  String get moonRelayTitle => 'Moon 中繼伺服器';

  @override
  String get moonRelayDesc =>
      '透過手動輸入 10 位 World ID / Seed，或匯入自建伺服器產生的 .moon 組態檔，加速內網穿透與中繼連通性';

  @override
  String get moonAddManual => '手動新增 ID';

  @override
  String get moonImportFile => '匯入 .moon';

  @override
  String get moonEmpty => '尚未接入任何 Moon 伺服器';

  @override
  String get moonSourceFile => '來源：.moon 本機檔案';

  @override
  String get moonSourceManual => '來源：手動 Orbit';

  @override
  String get moonDialogTitle => '新增 Moon';

  @override
  String get moonWorldIdLabel => 'World ID（10 位十六進位）';

  @override
  String get moonWorldIdHint => '例如 1a2b3c4d5e';

  @override
  String get moonSeedLabel => 'Seed 節點 ID（留空預設同 World ID）';

  @override
  String get moonSeedHint => '選填，10 位十六進位';

  @override
  String get moonRemarkLabel => '備註名稱（選填）';

  @override
  String get moonRemarkHint => '例如 中繼 Moon';

  @override
  String get moonRemoveTitle => '移除 Moon';

  @override
  String moonRemoveMsg(String id) {
    return '確定中斷並移除 Moon $id 嗎？';
  }

  @override
  String get planetConfigSection => 'Planet 組態';

  @override
  String get planetUseCustom => '使用自訂 Planet';

  @override
  String get planetCustomEnabledFallback => '已啟用本機自訂 planet 檔案';

  @override
  String get planetOfficialDesc => '目前使用 ZeroTier 官方預設 Planet';

  @override
  String get planetImportLocal => '從本機檔案匯入 Planet';

  @override
  String get planetImportLocalDesc => '選擇自訂 planet 二進位檔案';

  @override
  String get planetDownloadUrl => '從 URL 下載自訂 Planet';

  @override
  String get planetDownloadUrlDesc => '輸入 http:// 或 https:// 連結直接擷取並套用';

  @override
  String get planetTipTitle => '自訂 Planet 說明';

  @override
  String get planetTipDesc =>
      '切換或更新自訂 Planet 檔案後，用戶端會自動重載原生 ZeroTier 節點。若您使用私有 Planet，請確保控制器與本機使用同一份 planet 組態。';

  @override
  String get planetUrlDialogTitle => '從 URL 下載 Planet';

  @override
  String get downloadAndEnable => '下載並啟用';

  @override
  String get planetUrlLabel => 'Planet 下載網址';

  @override
  String get latencyMeasuring => '量測中';

  @override
  String get pathDirect => '直連路徑';

  @override
  String get pathRelay => '中繼路徑';

  @override
  String pathCount(int count) {
    return '($count 條路徑)';
  }

  @override
  String tilesSubtitle(int enabled, int max) {
    return '已啟用 $enabled / $max 個槽位';
  }

  @override
  String get tilesIntroTitle => '多網路控制中心快速切換';

  @override
  String tilesIntroDesc(int max) {
    return '最多可為 $max 個 ZeroTier 網路分別建立獨立的系統控制中心磁磚';
  }

  @override
  String get tilesCreateNew => '新增快速設定磚';

  @override
  String get tilesEmptyNoNet => '還沒有可用的網路\n先加入一個 ZeroTier 網路，再為它綁定控制中心磁磚';

  @override
  String get tilesEmptyNone => '尚未建立任何控制中心快速設定磚\n點擊上方按鈕即可為網路綁定獨立磁磚';

  @override
  String get tilesGoJoin => '去加入網路';

  @override
  String tilesSlotHeader(int slot, String label) {
    return '槽位 #$slot · $label';
  }

  @override
  String get tilesSlotActive => '目前處於活躍連線狀態';

  @override
  String get tilesSlotStandby => '待命中（點擊磁磚立即連線或切換）';

  @override
  String get tilesAddToQs => '新增至系統控制中心';

  @override
  String get tilesBindDialogTitle => '綁定控制中心快速設定磚';

  @override
  String get tilesBindConfirm => '綁定並新增至控制中心';

  @override
  String get tilesSelectNetwork => '選擇要綁定的網路';

  @override
  String get tilesLabelOptional => '磁磚顯示名稱（選填）';

  @override
  String get tilesLabelHint => '例如 家庭內網 / 辦公室';

  @override
  String get tilesRenameTitle => '修改磁磚名稱';

  @override
  String get tilesRenameLabel => '快速設定磚名稱';

  @override
  String get tilesRenameHint => '留空則使用網路名稱';

  @override
  String get tilesRemoveTitle => '移除快速設定磚';

  @override
  String tilesRemoveMsg(int slot) {
    return '確定停用並移除槽位 #$slot 的快速設定磚嗎？該網路本身不會被刪除。';
  }

  @override
  String get uiStyleTitle => 'UI 風格';

  @override
  String get uiStyleMaterialYou => 'Material You';

  @override
  String get uiStyleDesc => '支援擴充的風格引擎（目前：Material You）';

  @override
  String get themeMode => '主題模式';

  @override
  String get themeAuto => '自動';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get pureBlackMode => '純黑模式';

  @override
  String get standard => '標準';

  @override
  String get pureBlack => '純黑';

  @override
  String get themeColor => '主題色彩';

  @override
  String get followSystemColor => '系統動態取色';

  @override
  String get colorStyle => '配色風格';

  @override
  String get colorStyleVivid => '鮮豔';

  @override
  String get colorStyleTinted => '浸染';

  @override
  String get colorStyleSoft => '柔和';

  @override
  String get colorStyleMonochrome => '單色';

  @override
  String get colorGrid => '網格';

  @override
  String get colorSpectrum => '光譜';

  @override
  String get colorHue => '色相';

  @override
  String get colorSaturation => '飽和度';

  @override
  String get colorBrightness => '亮度';

  @override
  String get colorSliders => '滑桿';

  @override
  String get systemAccent => '系統強調色';

  @override
  String get pinWindow => '置頂';

  @override
  String get unpinWindow => '取消置頂';

  @override
  String get customColorTitle => '自訂顏色';

  @override
  String get hexColorHint => '例如 #386A20';

  @override
  String get navigationBarStyle => '底欄';

  @override
  String get floating => '懸浮';

  @override
  String get docked => '固定';

  @override
  String get tabAnimation => '分頁切換動畫';

  @override
  String get slide => '滑動';

  @override
  String get fade => '漸隱';

  @override
  String get liquidGlass => '液態玻璃';

  @override
  String get none => '關閉';

  @override
  String get ultra => '極致';

  @override
  String get fontScale => '字體縮放';

  @override
  String get fontScaleFollowSystem => '跟隨系統';

  @override
  String get msgInvalidNetworkId => '請輸入合法的 16 位十六進位 Network ID';

  @override
  String get msgDnsEmpty => '自訂 DNS 模式下請至少填寫一個 DNS 伺服器位址';

  @override
  String get msgInvalidIpv4Dns => '存在無效的 IPv4 DNS 位址';

  @override
  String get msgInvalidIpv6Dns => '存在無效的 IPv6 DNS 位址';

  @override
  String msgNetworkSaved(String id) {
    return '已儲存網路 $id';
  }

  @override
  String get msgConfigReapplied => '網路組態已更新並重新套用至目前通道';

  @override
  String get msgConfigSaved => '網路組態已儲存';

  @override
  String get msgNetworkDeleted => '已刪除網路';

  @override
  String get msgRefreshingPeers => '正在重新整理節點與路徑狀態';

  @override
  String get msgInvalidMoonId => '請輸入合法的 10 位十六進位 Moon World ID / Seed';

  @override
  String msgMoonAdded(String id) {
    return '已新增 Moon $id';
  }

  @override
  String msgMoonImported(String id) {
    return '已匯入並接入 Moon $id';
  }

  @override
  String msgMoonRemoved(String id) {
    return '已移除 Moon $id';
  }

  @override
  String get msgPlanetImported => '已匯入自訂 Planet 檔案，重連或自動重載後生效';

  @override
  String get msgPlanetUrlInvalid => '請輸入以 http:// 或 https:// 開頭的 Planet 下載連結';

  @override
  String get msgPlanetDownloaded => '自訂 Planet 下載成功並已啟用';

  @override
  String get msgPlanetMissing => '尚未匯入自訂 Planet 檔案，請先選擇檔案或透過 URL 下載';

  @override
  String get msgPlanetSwitchedCustom => '已切換至自訂 Planet';

  @override
  String get msgPlanetSwitchedOfficial => '已恢復官方預設 Planet';

  @override
  String get msgIdentityReset => '節點身分金鑰已重設，正在重新產生 Node ID';

  @override
  String get msgRecentsHidden => '已隱藏背景最近任務卡片';

  @override
  String get msgRecentsShown => '已恢復顯示背景最近任務卡片';

  @override
  String get msgCellularEnabled => '已允許在行動數據網路下執行 ZeroTier';

  @override
  String get msgCellularDisabled => '已限制僅在非計費網路下執行';

  @override
  String get msgIpv6Disabled => '已停用 ZeroTier 虛擬介面 IPv6';

  @override
  String get msgIpv6Enabled => '已啟用 ZeroTier 虛擬介面 IPv6';

  @override
  String get msgConnCheckDisabled => '已停用連線前網路連通性偵測';

  @override
  String get msgConnCheckEnabled => '已啟用連線前網路連通性偵測';

  @override
  String get msgAutostartEnabled => '已開啟開機自動啟動';

  @override
  String get msgAutostartDisabled => '已關閉開機自動啟動';

  @override
  String get msgDefaultNetworkUpdated => '已更新預設執行網路';
}
