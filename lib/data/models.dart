import 'package:flutter/foundation.dart';
import 'package:prism_ui/prism_ui.dart' show ColorStyle, ThemeMode;

/// Extensible UI style registry identifier.
/// Currently ships with [UiStyleId.materialYou]; add future styles here and
/// register their [UiStyleEngine] in `UiStyleRegistry`.
enum UiStyleId {
  materialYou('material_you');

  const UiStyleId(this.wireValue);
  final String wireValue;

  static UiStyleId fromWire(String? value) {
    for (final item in UiStyleId.values) {
      if (item.wireValue == value) return item;
    }
    return UiStyleId.materialYou;
  }
}

enum LiquidGlassMode {
  none('none'),
  standard('standard'),
  ultra('ultra');

  const LiquidGlassMode(this.wireValue);
  final String wireValue;

  static LiquidGlassMode fromWire(String? value) {
    for (final item in LiquidGlassMode.values) {
      if (item.wireValue == value) return item;
    }
    return LiquidGlassMode.standard;
  }
}

enum TabSwitchAnimation {
  slide('slide'),
  fade('fade');

  const TabSwitchAnimation(this.wireValue);
  final String wireValue;

  static TabSwitchAnimation fromWire(String? value) {
    for (final item in TabSwitchAnimation.values) {
      if (item.wireValue == value) return item;
    }
    return TabSwitchAnimation.slide;
  }
}

enum DnsMode {
  noDns('NO_DNS'),
  networkDns('NETWORK_DNS'),
  customDns('CUSTOM_DNS');

  const DnsMode(this.wireValue);
  final String wireValue;

  static DnsMode fromWire(String? value) {
    for (final item in DnsMode.values) {
      if (item.wireValue == value) return item;
    }
    return DnsMode.noDns;
  }
}

enum VpnConnectionState {
  disconnected('DISCONNECTED'),
  connecting('CONNECTING'),
  connected('CONNECTED'),
  error('ERROR');

  const VpnConnectionState(this.wireValue);
  final String wireValue;

  static VpnConnectionState fromWire(String? value) {
    for (final item in VpnConnectionState.values) {
      if (item.wireValue == value) return item;
    }
    return VpnConnectionState.disconnected;
  }
}

enum LiveNetworkStatus {
  requestingConfiguration('REQUESTING_CONFIGURATION'),
  ok('OK'),
  accessDenied('ACCESS_DENIED'),
  notFound('NOT_FOUND'),
  portError('PORT_ERROR'),
  clientTooOld('CLIENT_TOO_OLD'),
  authenticationRequired('AUTHENTICATION_REQUIRED'),
  unknown('UNKNOWN');

  const LiveNetworkStatus(this.wireValue);
  final String wireValue;

  static LiveNetworkStatus fromWire(String? value) {
    for (final item in LiveNetworkStatus.values) {
      if (item.wireValue == value) return item;
    }
    return LiveNetworkStatus.unknown;
  }
}

enum LivePeerRole {
  leaf('LEAF'),
  moon('MOON'),
  planet('PLANET');

  const LivePeerRole(this.wireValue);
  final String wireValue;

  static LivePeerRole fromWire(String? value) {
    for (final item in LivePeerRole.values) {
      if (item.wireValue == value) return item;
    }
    return LivePeerRole.leaf;
  }
}

const List<int> kDefaultSeedColors = <int>[
  0xFF386A20, // Material You Sage Green (ZeroTierOne-MD3E default)
  0xFFE07E00, // ZeroTier Brand Amber
  0xFF007AFF, // Ocean Blue
  0xFF6750A4, // Material Purple
  0xFF006A6A, // Teal
  0xFFB3261E, // Crimson
];

@immutable
class NetworkRecord {
  const NetworkRecord({
    required this.networkIdHex,
    this.name = '',
    this.routeViaZeroTier = false,
    this.dnsMode = DnsMode.noDns,
    this.customDnsV4Primary = '',
    this.customDnsV4Secondary = '',
    this.customDnsV6Primary = '',
    this.customDnsV6Secondary = '',
    this.lastConnectedAt = 0,
  });

  final String networkIdHex;
  final String name;
  final bool routeViaZeroTier;
  final DnsMode dnsMode;
  final String customDnsV4Primary;
  final String customDnsV4Secondary;
  final String customDnsV6Primary;
  final String customDnsV6Secondary;
  final int lastConnectedAt;

  String get displayName => name.trim().isNotEmpty ? name.trim() : networkIdHex;

  List<String> customDnsServers() => [
        customDnsV4Primary,
        customDnsV4Secondary,
        customDnsV6Primary,
        customDnsV6Secondary,
      ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList(growable: false);

  NetworkRecord copyWith({
    String? networkIdHex,
    String? name,
    bool? routeViaZeroTier,
    DnsMode? dnsMode,
    String? customDnsV4Primary,
    String? customDnsV4Secondary,
    String? customDnsV6Primary,
    String? customDnsV6Secondary,
    int? lastConnectedAt,
  }) =>
      NetworkRecord(
        networkIdHex: networkIdHex ?? this.networkIdHex,
        name: name ?? this.name,
        routeViaZeroTier: routeViaZeroTier ?? this.routeViaZeroTier,
        dnsMode: dnsMode ?? this.dnsMode,
        customDnsV4Primary: customDnsV4Primary ?? this.customDnsV4Primary,
        customDnsV4Secondary: customDnsV4Secondary ?? this.customDnsV4Secondary,
        customDnsV6Primary: customDnsV6Primary ?? this.customDnsV6Primary,
        customDnsV6Secondary: customDnsV6Secondary ?? this.customDnsV6Secondary,
        lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
      );

  Map<String, dynamic> toJson() => {
        'networkIdHex': networkIdHex,
        'name': name,
        'routeViaZeroTier': routeViaZeroTier,
        'dnsMode': dnsMode.wireValue,
        'customDnsV4Primary': customDnsV4Primary,
        'customDnsV4Secondary': customDnsV4Secondary,
        'customDnsV6Primary': customDnsV6Primary,
        'customDnsV6Secondary': customDnsV6Secondary,
        'lastConnectedAt': lastConnectedAt,
      };

  factory NetworkRecord.fromJson(Map<String, dynamic> json) => NetworkRecord(
        networkIdHex: (json['networkIdHex'] as String? ?? '').toLowerCase(),
        name: json['name'] as String? ?? '',
        routeViaZeroTier: json['routeViaZeroTier'] as bool? ?? false,
        dnsMode: DnsMode.fromWire(json['dnsMode'] as String?),
        customDnsV4Primary: json['customDnsV4Primary'] as String? ?? '',
        customDnsV4Secondary: json['customDnsV4Secondary'] as String? ?? '',
        customDnsV6Primary: json['customDnsV6Primary'] as String? ?? '',
        customDnsV6Secondary: json['customDnsV6Secondary'] as String? ?? '',
        lastConnectedAt: (json['lastConnectedAt'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is NetworkRecord &&
      other.networkIdHex == networkIdHex &&
      other.name == name &&
      other.routeViaZeroTier == routeViaZeroTier &&
      other.dnsMode == dnsMode &&
      other.customDnsV4Primary == customDnsV4Primary &&
      other.customDnsV4Secondary == customDnsV4Secondary &&
      other.customDnsV6Primary == customDnsV6Primary &&
      other.customDnsV6Secondary == customDnsV6Secondary &&
      other.lastConnectedAt == lastConnectedAt;

  @override
  int get hashCode => Object.hash(
        networkIdHex,
        name,
        routeViaZeroTier,
        dnsMode,
        customDnsV4Primary,
        customDnsV4Secondary,
        customDnsV6Primary,
        customDnsV6Secondary,
        lastConnectedAt,
      );
}

@immutable
class MoonOrbitRecord {
  const MoonOrbitRecord({
    required this.worldIdHex,
    required this.seedHex,
    this.label = '',
    this.fromFile = false,
  });

  final String worldIdHex;
  final String seedHex;
  final String label;
  final bool fromFile;

  Map<String, dynamic> toJson() => {
        'worldIdHex': worldIdHex,
        'seedHex': seedHex,
        'label': label,
        'fromFile': fromFile,
      };

  factory MoonOrbitRecord.fromJson(Map<String, dynamic> json) =>
      MoonOrbitRecord(
        worldIdHex: (json['worldIdHex'] as String? ?? '').toLowerCase(),
        seedHex: (json['seedHex'] as String? ?? '').toLowerCase(),
        label: json['label'] as String? ?? '',
        fromFile: json['fromFile'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is MoonOrbitRecord &&
      other.worldIdHex == worldIdHex &&
      other.seedHex == seedHex &&
      other.label == label &&
      other.fromFile == fromFile;

  @override
  int get hashCode => Object.hash(worldIdHex, seedHex, label, fromFile);
}

@immutable
class QuickTileSlot {
  const QuickTileSlot({
    required this.slotIndex,
    required this.networkIdHex,
    this.customLabel = '',
  });

  /// 1..8
  final int slotIndex;
  final String networkIdHex;
  final String customLabel;

  QuickTileSlot copyWith({
    int? slotIndex,
    String? networkIdHex,
    String? customLabel,
  }) =>
      QuickTileSlot(
        slotIndex: slotIndex ?? this.slotIndex,
        networkIdHex: networkIdHex ?? this.networkIdHex,
        customLabel: customLabel ?? this.customLabel,
      );

  Map<String, dynamic> toJson() => {
        'slotIndex': slotIndex,
        'networkIdHex': networkIdHex,
        'customLabel': customLabel,
      };

  factory QuickTileSlot.fromJson(Map<String, dynamic> json) => QuickTileSlot(
        slotIndex: (json['slotIndex'] as num?)?.toInt() ?? 1,
        networkIdHex: (json['networkIdHex'] as String? ?? '').toLowerCase(),
        customLabel: json['customLabel'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is QuickTileSlot &&
      other.slotIndex == slotIndex &&
      other.networkIdHex == networkIdHex &&
      other.customLabel == customLabel;

  @override
  int get hashCode => Object.hash(slotIndex, networkIdHex, customLabel);
}

@immutable
class AppearanceSettings {
  const AppearanceSettings({
    this.uiStyle = UiStyleId.materialYou,
    this.themeMode = ThemeMode.system,
    this.pureBlack = false,
    this.primaryColor,
    this.primaryColors = kDefaultSeedColors,
    this.colorStyle = ColorStyle.vivid,
    this.floatingNavigationBar = true,
    this.predictiveBack = true,
    this.tabAnimation = TabSwitchAnimation.slide,
    this.liquidGlassMode = LiquidGlassMode.standard,
    this.fontScale,
  });

  final UiStyleId uiStyle;
  final ThemeMode themeMode;
  final bool pureBlack;

  /// Null means follow system Monet / OS accent dynamic color.
  final int? primaryColor;
  final List<int> primaryColors;
  final ColorStyle colorStyle;
  final bool floatingNavigationBar;
  final bool predictiveBack;
  final TabSwitchAnimation tabAnimation;
  final LiquidGlassMode liquidGlassMode;

  /// Null means follow system text scaling; otherwise 0.8..1.4.
  final double? fontScale;

  static const _unset = Object();

  AppearanceSettings copyWith({
    UiStyleId? uiStyle,
    ThemeMode? themeMode,
    bool? pureBlack,
    Object? primaryColor = _unset,
    List<int>? primaryColors,
    ColorStyle? colorStyle,
    bool? floatingNavigationBar,
    bool? predictiveBack,
    TabSwitchAnimation? tabAnimation,
    LiquidGlassMode? liquidGlassMode,
    Object? fontScale = _unset,
  }) =>
      AppearanceSettings(
        uiStyle: uiStyle ?? this.uiStyle,
        themeMode: themeMode ?? this.themeMode,
        pureBlack: pureBlack ?? this.pureBlack,
        primaryColor: primaryColor == _unset
            ? this.primaryColor
            : primaryColor as int?,
        primaryColors: primaryColors ?? this.primaryColors,
        colorStyle: colorStyle ?? this.colorStyle,
        floatingNavigationBar:
            floatingNavigationBar ?? this.floatingNavigationBar,
        predictiveBack: predictiveBack ?? this.predictiveBack,
        tabAnimation: tabAnimation ?? this.tabAnimation,
        liquidGlassMode: liquidGlassMode ?? this.liquidGlassMode,
        fontScale:
            fontScale == _unset ? this.fontScale : fontScale as double?,
      );

  Map<String, dynamic> toJson() => {
        'uiStyle': uiStyle.wireValue,
        'themeMode': themeMode.name,
        'pureBlack': pureBlack,
        'primaryColor': primaryColor,
        'primaryColors': primaryColors,
        'colorStyle': colorStyle.name,
        'floatingNavigationBar': floatingNavigationBar,
        'predictiveBack': predictiveBack,
        'tabAnimation': tabAnimation.wireValue,
        'liquidGlassMode': liquidGlassMode.wireValue,
        'fontScale': fontScale,
      };

  factory AppearanceSettings.fromJson(Map<String, dynamic> json) {
    final rawColors = json['primaryColors'];
    final parsedColors = rawColors is List
        ? rawColors.whereType<num>().map((e) => e.toInt()).toList()
        : kDefaultSeedColors;
    final rawThemeMode = json['themeMode'] as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == rawThemeMode,
      orElse: () => ThemeMode.system,
    );
    final rawColorStyle = json['colorStyle'] as String?;
    final colorStyle = ColorStyle.values.firstWhere(
      (s) => s.name == rawColorStyle,
      orElse: () => ColorStyle.vivid,
    );
    return AppearanceSettings(
      uiStyle: UiStyleId.fromWire(json['uiStyle'] as String?),
      themeMode: themeMode,
      pureBlack: json['pureBlack'] as bool? ?? false,
      primaryColor: (json['primaryColor'] as num?)?.toInt(),
      primaryColors: parsedColors.isEmpty ? kDefaultSeedColors : parsedColors,
      colorStyle: colorStyle,
      floatingNavigationBar: json['floatingNavigationBar'] as bool? ?? true,
      predictiveBack: json['predictiveBack'] as bool? ?? true,
      tabAnimation: TabSwitchAnimation.fromWire(json['tabAnimation'] as String?),
      liquidGlassMode:
          LiquidGlassMode.fromWire(json['liquidGlassMode'] as String?),
      fontScale: (json['fontScale'] as num?)?.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppearanceSettings &&
      other.uiStyle == uiStyle &&
      other.themeMode == themeMode &&
      other.pureBlack == pureBlack &&
      other.primaryColor == primaryColor &&
      listEquals(other.primaryColors, primaryColors) &&
      other.colorStyle == colorStyle &&
      other.floatingNavigationBar == floatingNavigationBar &&
      other.predictiveBack == predictiveBack &&
      other.tabAnimation == tabAnimation &&
      other.liquidGlassMode == liquidGlassMode &&
      other.fontScale == fontScale;

  @override
  int get hashCode => Object.hash(
        uiStyle,
        themeMode,
        pureBlack,
        primaryColor,
        Object.hashAll(primaryColors),
        colorStyle,
        floatingNavigationBar,
        predictiveBack,
        tabAnimation,
        liquidGlassMode,
        fontScale,
      );
}

@immutable
class AndroidPlatformSettings {
  const AndroidPlatformSettings({
    this.hideFromRecents = false,
    this.useCellularData = false,
  });

  final bool hideFromRecents;
  final bool useCellularData;

  AndroidPlatformSettings copyWith({
    bool? hideFromRecents,
    bool? useCellularData,
  }) =>
      AndroidPlatformSettings(
        hideFromRecents: hideFromRecents ?? this.hideFromRecents,
        useCellularData: useCellularData ?? this.useCellularData,
      );

  Map<String, dynamic> toJson() => {
        'hideFromRecents': hideFromRecents,
        'useCellularData': useCellularData,
      };

  factory AndroidPlatformSettings.fromJson(Map<String, dynamic> json) =>
      AndroidPlatformSettings(
        hideFromRecents: json['hideFromRecents'] as bool? ?? false,
        useCellularData: json['useCellularData'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is AndroidPlatformSettings &&
      other.hideFromRecents == hideFromRecents &&
      other.useCellularData == useCellularData;

  @override
  int get hashCode => Object.hash(hideFromRecents, useCellularData);
}

@immutable
class DesktopPlatformSettings {
  const DesktopPlatformSettings({
    this.launchAtStartup = false,
    this.silentLaunchToTray = false,
    this.minimizeToTrayOnClose = true,
    this.autoRunOnLaunch = false,
    this.defaultAutoRunNetworkIdHex,
  });

  final bool launchAtStartup;
  final bool silentLaunchToTray;
  final bool minimizeToTrayOnClose;
  final bool autoRunOnLaunch;

  /// Null means not explicitly pinned: auto-run falls back to last connected
  /// network (or first network if never connected).
  final String? defaultAutoRunNetworkIdHex;

  static const _unset = Object();

  DesktopPlatformSettings copyWith({
    bool? launchAtStartup,
    bool? silentLaunchToTray,
    bool? minimizeToTrayOnClose,
    bool? autoRunOnLaunch,
    Object? defaultAutoRunNetworkIdHex = _unset,
  }) =>
      DesktopPlatformSettings(
        launchAtStartup: launchAtStartup ?? this.launchAtStartup,
        silentLaunchToTray: silentLaunchToTray ?? this.silentLaunchToTray,
        minimizeToTrayOnClose:
            minimizeToTrayOnClose ?? this.minimizeToTrayOnClose,
        autoRunOnLaunch: autoRunOnLaunch ?? this.autoRunOnLaunch,
        defaultAutoRunNetworkIdHex: defaultAutoRunNetworkIdHex == _unset
            ? this.defaultAutoRunNetworkIdHex
            : defaultAutoRunNetworkIdHex as String?,
      );

  Map<String, dynamic> toJson() => {
        'launchAtStartup': launchAtStartup,
        'silentLaunchToTray': silentLaunchToTray,
        'minimizeToTrayOnClose': minimizeToTrayOnClose,
        'autoRunOnLaunch': autoRunOnLaunch,
        'defaultAutoRunNetworkIdHex': defaultAutoRunNetworkIdHex,
      };

  factory DesktopPlatformSettings.fromJson(Map<String, dynamic> json) =>
      DesktopPlatformSettings(
        launchAtStartup: json['launchAtStartup'] as bool? ?? false,
        silentLaunchToTray: json['silentLaunchToTray'] as bool? ?? false,
        minimizeToTrayOnClose: json['minimizeToTrayOnClose'] as bool? ?? true,
        autoRunOnLaunch: json['autoRunOnLaunch'] as bool? ?? false,
        defaultAutoRunNetworkIdHex:
            (json['defaultAutoRunNetworkIdHex'] as String?)?.toLowerCase(),
      );

  @override
  bool operator ==(Object other) =>
      other is DesktopPlatformSettings &&
      other.launchAtStartup == launchAtStartup &&
      other.silentLaunchToTray == silentLaunchToTray &&
      other.minimizeToTrayOnClose == minimizeToTrayOnClose &&
      other.autoRunOnLaunch == autoRunOnLaunch &&
      other.defaultAutoRunNetworkIdHex == defaultAutoRunNetworkIdHex;

  @override
  int get hashCode => Object.hash(
        launchAtStartup,
        silentLaunchToTray,
        minimizeToTrayOnClose,
        autoRunOnLaunch,
        defaultAutoRunNetworkIdHex,
      );
}

@immutable
class AppSettings {
  const AppSettings({
    this.appearance = const AppearanceSettings(),
    this.android = const AndroidPlatformSettings(),
    this.desktop = const DesktopPlatformSettings(),
    this.languageTag = '',
    this.disableIpv6 = false,
    this.disableConnectivityCheck = false,
    this.useCustomPlanet = false,
    this.customPlanetSource = '',
    this.nodeIdHex = '',
  });

  final AppearanceSettings appearance;
  final AndroidPlatformSettings android;
  final DesktopPlatformSettings desktop;

  /// '', 'zh-CN', 'zh-TW', 'en'
  final String languageTag;
  final bool disableIpv6;
  final bool disableConnectivityCheck;
  final bool useCustomPlanet;
  final String customPlanetSource;
  final String nodeIdHex;

  AppSettings copyWith({
    AppearanceSettings? appearance,
    AndroidPlatformSettings? android,
    DesktopPlatformSettings? desktop,
    String? languageTag,
    bool? disableIpv6,
    bool? disableConnectivityCheck,
    bool? useCustomPlanet,
    String? customPlanetSource,
    String? nodeIdHex,
  }) =>
      AppSettings(
        appearance: appearance ?? this.appearance,
        android: android ?? this.android,
        desktop: desktop ?? this.desktop,
        languageTag: languageTag ?? this.languageTag,
        disableIpv6: disableIpv6 ?? this.disableIpv6,
        disableConnectivityCheck:
            disableConnectivityCheck ?? this.disableConnectivityCheck,
        useCustomPlanet: useCustomPlanet ?? this.useCustomPlanet,
        customPlanetSource: customPlanetSource ?? this.customPlanetSource,
        nodeIdHex: nodeIdHex ?? this.nodeIdHex,
      );

  Map<String, dynamic> toJson() => {
        'appearance': appearance.toJson(),
        'android': android.toJson(),
        'desktop': desktop.toJson(),
        'languageTag': languageTag,
        'disableIpv6': disableIpv6,
        'disableConnectivityCheck': disableConnectivityCheck,
        'useCustomPlanet': useCustomPlanet,
        'customPlanetSource': customPlanetSource,
        'nodeIdHex': nodeIdHex,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        appearance: json['appearance'] is Map<String, dynamic>
            ? AppearanceSettings.fromJson(
                json['appearance'] as Map<String, dynamic>,
              )
            : const AppearanceSettings(),
        android: json['android'] is Map<String, dynamic>
            ? AndroidPlatformSettings.fromJson(
                json['android'] as Map<String, dynamic>,
              )
            : const AndroidPlatformSettings(),
        desktop: json['desktop'] is Map<String, dynamic>
            ? DesktopPlatformSettings.fromJson(
                json['desktop'] as Map<String, dynamic>,
              )
            : const DesktopPlatformSettings(),
        languageTag: json['languageTag'] as String? ?? '',
        disableIpv6: json['disableIpv6'] as bool? ?? false,
        disableConnectivityCheck:
            json['disableConnectivityCheck'] as bool? ?? false,
        useCustomPlanet: json['useCustomPlanet'] as bool? ?? false,
        customPlanetSource: json['customPlanetSource'] as String? ?? '',
        nodeIdHex: (json['nodeIdHex'] as String? ?? '').toLowerCase(),
      );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.appearance == appearance &&
      other.android == android &&
      other.desktop == desktop &&
      other.languageTag == languageTag &&
      other.disableIpv6 == disableIpv6 &&
      other.disableConnectivityCheck == disableConnectivityCheck &&
      other.useCustomPlanet == useCustomPlanet &&
      other.customPlanetSource == customPlanetSource &&
      other.nodeIdHex == nodeIdHex;

  @override
  int get hashCode => Object.hash(
        appearance,
        android,
        desktop,
        languageTag,
        disableIpv6,
        disableConnectivityCheck,
        useCustomPlanet,
        customPlanetSource,
        nodeIdHex,
      );
}

@immutable
class PersistedState {
  const PersistedState({
    this.networks = const [],
    this.moons = const [],
    this.tileSlots = const [],
    this.settings = const AppSettings(),
  });

  final List<NetworkRecord> networks;
  final List<MoonOrbitRecord> moons;
  final List<QuickTileSlot> tileSlots;
  final AppSettings settings;

  PersistedState copyWith({
    List<NetworkRecord>? networks,
    List<MoonOrbitRecord>? moons,
    List<QuickTileSlot>? tileSlots,
    AppSettings? settings,
  }) =>
      PersistedState(
        networks: networks ?? this.networks,
        moons: moons ?? this.moons,
        tileSlots: tileSlots ?? this.tileSlots,
        settings: settings ?? this.settings,
      );

  Map<String, dynamic> toJson() => {
        'networks': networks.map((e) => e.toJson()).toList(),
        'moons': moons.map((e) => e.toJson()).toList(),
        'tileSlots': tileSlots.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
      };

  factory PersistedState.fromJson(Map<String, dynamic> json) => PersistedState(
        networks: (json['networks'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(NetworkRecord.fromJson)
            .toList(),
        moons: (json['moons'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MoonOrbitRecord.fromJson)
            .toList(),
        tileSlots: (json['tileSlots'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(QuickTileSlot.fromJson)
            .toList(),
        settings: json['settings'] is Map<String, dynamic>
            ? AppSettings.fromJson(json['settings'] as Map<String, dynamic>)
            : const AppSettings(),
      );
}

@immutable
class LiveNetworkDetail {
  const LiveNetworkDetail({
    required this.networkIdHex,
    this.name = '',
    this.status = LiveNetworkStatus.unknown,
    this.type = 'PRIVATE',
    this.macAddress = '',
    this.mtu = 2800,
    this.broadcastEnabled = true,
    this.bridgeEnabled = false,
    this.assignedAddresses = const [],
    this.managedRoutes = const [],
    this.dnsDomain = '',
    this.dnsServers = const [],
  });

  final String networkIdHex;
  final String name;
  final LiveNetworkStatus status;
  final String type;
  final String macAddress;
  final int mtu;
  final bool broadcastEnabled;
  final bool bridgeEnabled;
  final List<String> assignedAddresses;
  final List<String> managedRoutes;
  final String dnsDomain;
  final List<String> dnsServers;

  factory LiveNetworkDetail.fromJson(Map<String, dynamic> json) =>
      LiveNetworkDetail(
        networkIdHex: (json['networkIdHex'] as String? ?? '').toLowerCase(),
        name: json['name'] as String? ?? '',
        status: LiveNetworkStatus.fromWire(json['status'] as String?),
        type: json['type'] as String? ?? 'PRIVATE',
        macAddress: json['macAddress'] as String? ?? '',
        mtu: (json['mtu'] as num?)?.toInt() ?? 2800,
        broadcastEnabled: json['broadcastEnabled'] as bool? ?? true,
        bridgeEnabled: json['bridgeEnabled'] as bool? ?? false,
        assignedAddresses:
            (json['assignedAddresses'] as List<dynamic>? ?? const [])
                .map((e) => e.toString())
                .toList(),
        managedRoutes: (json['managedRoutes'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        dnsDomain: json['dnsDomain'] as String? ?? '',
        dnsServers: (json['dnsServers'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

@immutable
class LivePeerInfo {
  const LivePeerInfo({
    required this.addressHex,
    required this.role,
    this.latencyMs = -1,
    this.version = '-',
    this.activePath = '',
    this.isDirect = false,
    this.pathCount = 0,
  });

  final String addressHex;
  final LivePeerRole role;
  final int latencyMs;
  final String version;
  final String activePath;
  final bool isDirect;
  final int pathCount;

  factory LivePeerInfo.fromJson(Map<String, dynamic> json) => LivePeerInfo(
        addressHex: (json['addressHex'] as String? ?? '').toLowerCase(),
        role: LivePeerRole.fromWire(json['role'] as String?),
        latencyMs: (json['latencyMs'] as num?)?.toInt() ?? -1,
        version: json['version'] as String? ?? '-',
        activePath: json['activePath'] as String? ?? '',
        isDirect: json['isDirect'] as bool? ?? false,
        pathCount: (json['pathCount'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class ZeroTierRuntimeSnapshot {
  const ZeroTierRuntimeSnapshot({
    this.connectionState = VpnConnectionState.disconnected,
    this.activeNetworkIdHex,
    this.nodeIdHex = '',
    this.nodeOnline = false,
    this.coreVersion = '1.12.2',
    this.liveNetworkDetail,
    this.peers = const [],
    this.lastError,
    this.connectedSinceMs,
  });

  final VpnConnectionState connectionState;
  final String? activeNetworkIdHex;
  final String nodeIdHex;
  final bool nodeOnline;
  final String coreVersion;
  final LiveNetworkDetail? liveNetworkDetail;
  final List<LivePeerInfo> peers;
  final String? lastError;
  final int? connectedSinceMs;

  static const _unset = Object();

  ZeroTierRuntimeSnapshot copyWith({
    VpnConnectionState? connectionState,
    Object? activeNetworkIdHex = _unset,
    String? nodeIdHex,
    bool? nodeOnline,
    String? coreVersion,
    Object? liveNetworkDetail = _unset,
    List<LivePeerInfo>? peers,
    Object? lastError = _unset,
    Object? connectedSinceMs = _unset,
  }) =>
      ZeroTierRuntimeSnapshot(
        connectionState: connectionState ?? this.connectionState,
        activeNetworkIdHex: activeNetworkIdHex == _unset
            ? this.activeNetworkIdHex
            : activeNetworkIdHex as String?,
        nodeIdHex: nodeIdHex ?? this.nodeIdHex,
        nodeOnline: nodeOnline ?? this.nodeOnline,
        coreVersion: coreVersion ?? this.coreVersion,
        liveNetworkDetail: liveNetworkDetail == _unset
            ? this.liveNetworkDetail
            : liveNetworkDetail as LiveNetworkDetail?,
        peers: peers ?? this.peers,
        lastError: lastError == _unset ? this.lastError : lastError as String?,
        connectedSinceMs: connectedSinceMs == _unset
            ? this.connectedSinceMs
            : connectedSinceMs as int?,
      );

  factory ZeroTierRuntimeSnapshot.fromJson(Map<String, dynamic> json) =>
      ZeroTierRuntimeSnapshot(
        connectionState:
            VpnConnectionState.fromWire(json['connectionState'] as String?),
        activeNetworkIdHex:
            (json['activeNetworkIdHex'] as String?)?.toLowerCase(),
        nodeIdHex: (json['nodeIdHex'] as String? ?? '').toLowerCase(),
        nodeOnline: json['nodeOnline'] as bool? ?? false,
        coreVersion: json['coreVersion'] as String? ?? '1.12.2',
        liveNetworkDetail: json['liveNetworkDetail'] is Map<String, dynamic>
            ? LiveNetworkDetail.fromJson(
                json['liveNetworkDetail'] as Map<String, dynamic>,
              )
            : null,
        peers: (json['peers'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(LivePeerInfo.fromJson)
            .toList(),
        lastError: json['lastError'] as String?,
        connectedSinceMs: (json['connectedSinceMs'] as num?)?.toInt(),
      );
}
