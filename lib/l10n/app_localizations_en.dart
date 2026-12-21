// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get predictiveBack => 'Predictive back gesture';

  @override
  String get appName => 'ZeroTier One';

  @override
  String get tabNetworks => 'Networks';

  @override
  String get tabPeers => 'Peers';

  @override
  String get tabSettings => 'Settings';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get reset => 'Reset';

  @override
  String get copy => 'Copy';

  @override
  String get cut => 'Cut';

  @override
  String get paste => 'Paste';

  @override
  String get selectAll => 'Select All';

  @override
  String get select => 'Select';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noSearchResults => 'No results';

  @override
  String get more => 'More';

  @override
  String get sort => 'Sort';

  @override
  String get submit => 'Submit';

  @override
  String get dialog => 'Dialog';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get about => 'About';

  @override
  String get exit => 'Exit';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceDesc => 'Theme style, liquid glass & navigation';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get quickTilesTitle => 'Quick Settings Tiles';

  @override
  String quickTilesSummary(int enabled, int max) {
    return '$enabled / $max tiles enabled';
  }

  @override
  String get sectionApp => 'App';

  @override
  String get sectionNetworkSettings => 'Network Settings';

  @override
  String get sectionBackground => 'Background';

  @override
  String get sectionOther => 'Other';

  @override
  String get localNodeLabel => 'Local ZeroTier Node';

  @override
  String get waitingGenerate => 'Generating...';

  @override
  String copiedNodeId(String id) {
    return 'Copied Node ID: $id';
  }

  @override
  String settingsNodeMeta(String coreVersion, String state, int count) {
    return 'Core v$coreVersion · $state · $count joined';
  }

  @override
  String get vpnConnected => 'VPN Connected';

  @override
  String get vpnConnecting => 'Connecting';

  @override
  String get vpnError => 'Error';

  @override
  String get vpnDisconnected => 'Disconnected';

  @override
  String get useCellularTitle => 'Use Cellular Data';

  @override
  String get useCellularDesc =>
      'Allow maintaining ZeroTier tunnel over mobile networks';

  @override
  String get disableIpv6Title => 'Disable Virtual IPv6';

  @override
  String get disableIpv6Desc =>
      'Assign and route IPv4 traffic only on the virtual interface';

  @override
  String get disableConnCheckTitle => 'Disable Connectivity Check';

  @override
  String get disableConnCheckDesc =>
      'Do not check for network connectivity before trying to connect to ZeroTier';

  @override
  String get resetIdentityTitle => 'Reset Node Identity';

  @override
  String get resetIdentityDesc =>
      'Delete local keypair files and generate a new 10-digit Node ID';

  @override
  String get resetIdentityDialogMsg =>
      'Resetting deletes identity.public and identity.secret and generates a brand new 10-digit Node ID. All private networks will need to re-authorize this node. Continue?';

  @override
  String get resetIdentityConfirm => 'Reset';

  @override
  String get hideRecentsTitle => 'Hide Recents Card';

  @override
  String get hideRecentsDesc => 'Hide app card from system Recents';

  @override
  String get keepAliveTitle => 'Background Keep-Alive';

  @override
  String get keepAliveDescIgnoring =>
      'Battery optimization ignored; tap to open battery management';

  @override
  String get keepAliveDescDefault => 'Open system battery management';

  @override
  String get desktopAutostartTitle => 'Launch at Startup';

  @override
  String get desktopAutostartDesc =>
      'Start ZeroTier One automatically when signing in';

  @override
  String get desktopSilentLaunchTitle => 'Silent Launch to Tray';

  @override
  String get desktopSilentLaunchDesc =>
      'Hide main window into system tray on startup';

  @override
  String get desktopMinimizeToTrayTitle => 'Minimize to Tray on Close';

  @override
  String get desktopMinimizeToTrayDesc =>
      'Keep running in system tray when closing the main window';

  @override
  String get desktopAutoRunTitle => 'Auto-Run After Launch';

  @override
  String get desktopAutoRunDesc =>
      'Automatically connect to the default or last active network when client opens';

  @override
  String get desktopDefaultNetworkTitle => 'Default Auto-Run Network';

  @override
  String get desktopDefaultNetworkAuto => 'Not set';

  @override
  String get desktopDefaultNetworkDesc =>
      'Connected automatically when Auto-Run is enabled';

  @override
  String get desktopSetAsDefaultNetwork => 'Set as Default Auto-Run Network';

  @override
  String get desktopSetAsDefaultNetworkDesc =>
      'Prioritize this network when client auto-runs on launch';

  @override
  String get tagDefaultAutoRun => 'Default Auto-Run';

  @override
  String get trayShowWindow => 'Show Window';

  @override
  String get trayConnect => 'Connect';

  @override
  String get trayDisconnect => 'Disconnect';

  @override
  String get traySwitchNetwork => 'Switch Network';

  @override
  String get trayAutostart => 'Launch at Startup';

  @override
  String get trayExit => 'Exit ZeroTier One';

  @override
  String aboutRowDesc(String version) {
    return 'Version $version · Open source licenses';
  }

  @override
  String get aboutAttributionTitle => 'Upstream & Open Source';

  @override
  String get aboutAttributionBody =>
      'Powered by ZeroTier One native core (v1.12.2) with FlClash prism_ui Liquid Glass design system and Material You dynamic theming. Licensed under GPL-3.0.';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String coreVersionLabel(String version) {
    return 'ZeroTier Core v$version';
  }

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String nodePrefix(String id) {
    return 'Node $id';
  }

  @override
  String get nodeInitializing => 'Initializing node';

  @override
  String get stateOnline => 'Online';

  @override
  String get stateConnecting => 'Connecting';

  @override
  String get stateError => 'Error';

  @override
  String get stateReady => 'Ready';

  @override
  String get stateOffline => 'Offline';

  @override
  String get networksEmptyMsg =>
      'No ZeroTier networks yet\nTap above to enter a 16-digit Network ID';

  @override
  String joinedNetworksHeader(int count) {
    return 'Joined Networks ($count)';
  }

  @override
  String get detailPlaceholderTitle => 'Network Details';

  @override
  String get detailPlaceholderDesc =>
      'Join and select any ZeroTier network on the left to view assigned IPs, virtual MAC, managed routes, and custom DNS';

  @override
  String get heroConnected => 'Tunnel Connected';

  @override
  String get heroConnecting => 'Handshaking & connecting...';

  @override
  String get heroError => 'Connection Error';

  @override
  String get heroDisconnected => 'Not Connected';

  @override
  String get localNodeId => 'Local Node ID';

  @override
  String get copyId => 'Copy ID';

  @override
  String peersCountMeta(int count) {
    return 'Peers $count';
  }

  @override
  String get planetCustom => 'Custom Planet';

  @override
  String get planetOfficial => 'Official Planet';

  @override
  String get joinNetwork => 'Join Network';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connectingEllipsis => 'Connecting...';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get tagDefaultRoute => 'Default Route';

  @override
  String get tagNetworkDns => 'Network DNS';

  @override
  String get tagCustomDns => 'Custom DNS';

  @override
  String tagQuickTile(int slot) {
    return 'Quick Tile #$slot';
  }

  @override
  String get statusOk => 'OK · Authorized';

  @override
  String get statusRequestingConfig => 'Requesting Configuration';

  @override
  String get statusAccessDenied => 'Access Denied';

  @override
  String get statusNotFound => 'Network Not Found';

  @override
  String get statusPortError => 'Port Error';

  @override
  String get statusClientTooOld => 'Client Too Old';

  @override
  String get statusAuthRequired => 'Authentication Required';

  @override
  String get statusUnknown => 'Unknown Status';

  @override
  String get networkIdHint => '16-digit hexadecimal Network ID';

  @override
  String get pasteFromClipboard => 'Paste from clipboard';

  @override
  String get clipboardNoHex => 'No hexadecimal text found in clipboard';

  @override
  String get scanQrShort => 'Scan QR';

  @override
  String get scanQrImageShort => 'QR Image';

  @override
  String get scanQrFromClipboard => 'Clipboard QR';

  @override
  String get scanQrCode => 'Scan Network QR Code';

  @override
  String get qrScanHint =>
      'Align the ZeroTier network QR code within the frame';

  @override
  String get qrPickFromGallery => 'Choose QR Image';

  @override
  String get qrToggleFlash => 'Flashlight';

  @override
  String get qrInvalidNetworkId =>
      'No valid 16-digit ZeroTier Network ID found';

  @override
  String get qrNotFoundInImage => 'No QR code detected in this image';

  @override
  String get qrNoImageInClipboard => 'No image found in clipboard';

  @override
  String qrScannedId(String id) {
    return 'Scanned Network ID: $id';
  }

  @override
  String get sectionConnectRoute => 'Connection & Routing';

  @override
  String get connectImmediatelyTitle => 'Connect Immediately';

  @override
  String get connectImmediatelyDesc =>
      'Start ZeroTier tunnel right after saving this network';

  @override
  String get defaultRouteTitle => 'Global Route';

  @override
  String get defaultRouteDesc =>
      'Route all default traffic via ZeroTier managed default route';

  @override
  String get sectionDns => 'DNS Settings';

  @override
  String get dnsModeTitle => 'DNS Mode';

  @override
  String get dnsModeDesc =>
      'Choose DNS resolution mode for this virtual network';

  @override
  String get dnsModeNone => 'Do not use ZeroTier DNS';

  @override
  String get networkDnsUnavailable =>
      'No DNS servers were provided. macOS will keep using its current DNS settings.';

  @override
  String get dnsModeNetwork => 'Use Network DNS';

  @override
  String get dnsModeCustom => 'Custom DNS Servers';

  @override
  String get customDnsTitle => 'Custom DNS Servers';

  @override
  String get dnsV4Primary => 'Primary IPv4 DNS';

  @override
  String get dnsV4SecondaryOpt => 'Secondary IPv4 DNS (optional)';

  @override
  String get dnsV6PrimaryOpt => 'Primary IPv6 DNS (optional)';

  @override
  String get dnsV6SecondaryOpt => 'Secondary IPv6 DNS (optional)';

  @override
  String get joinAndConnect => 'Join & Connect';

  @override
  String get saveNetwork => 'Save Network';

  @override
  String get networkDetailTitle => 'Network Details';

  @override
  String get deleteNetwork => 'Delete Network';

  @override
  String deleteNetworkConfirmMsg(String name) {
    return 'Delete network \"$name\"? Any bound Quick Settings tile slot will also be released.';
  }

  @override
  String get networkNotExist => 'Network no longer exists';

  @override
  String copiedLabelValue(String label, String value) {
    return 'Copied $label: $value';
  }

  @override
  String detailStatusConnected(String status) {
    return 'Connected · $status';
  }

  @override
  String get detailStatusConnecting => 'Establishing tunnel...';

  @override
  String get detailStatusOtherActive =>
      'Another network is active; tap below to switch to this network';

  @override
  String get detailStatusDisconnected => 'Not connected';

  @override
  String get switchToNetwork => 'Switch to Network';

  @override
  String get connectNetwork => 'Connect';

  @override
  String get sectionTelemetry => 'Live Telemetry';

  @override
  String get telemetryStatus => 'Status';

  @override
  String get telemetryType => 'Type';

  @override
  String get telemetryMac => 'Virtual MAC';

  @override
  String get telemetryMtuFlags => 'MTU / Broadcast / Bridge';

  @override
  String telemetryMtuSummary(int mtu, String broadcast, String bridge) {
    return 'MTU $mtu · Broadcast $broadcast · Bridge $bridge';
  }

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get telemetryAssignedIp => 'Assigned Virtual IPs';

  @override
  String get waitingControllerIp => 'Waiting for controller';

  @override
  String telemetryRoutes(int count) {
    return 'Managed Routes ($count)';
  }

  @override
  String get noManagedRoutes => 'No managed routes';

  @override
  String get telemetryNetworkDns => 'Network DNS';

  @override
  String dnsSearchDomain(String domain) {
    return 'Domain: $domain';
  }

  @override
  String get sectionNetworkConfig => 'Network Configuration';

  @override
  String get defaultRouteDetailDesc =>
      'Forward traffic through ZeroTier managed 0.0.0.0/0 exit route';

  @override
  String get dnsResolveMode => 'DNS Resolution Mode';

  @override
  String get saveNetworkConfig => 'Save Configuration';

  @override
  String tileBoundSlot(int slot) {
    return 'Bound Tile Slot #$slot';
  }

  @override
  String get tileBoundDesc => 'Tap to request adding to system Quick Settings';

  @override
  String get tileCreateTitle => 'Create Quick Settings Tile';

  @override
  String get tileCreateDesc => 'Assign an independent Quick Settings tile slot';

  @override
  String get sectionQrCode => 'Network QR Code';

  @override
  String get qrCodeDesc => 'Scan with ZeroTier One to join this network';

  @override
  String get refreshPeers => 'Refresh Peers';

  @override
  String get peersSubtabOnline => 'Online Peers';

  @override
  String get filterAll => 'All';

  @override
  String get peersEmptyNoActive =>
      'No active peers discovered\nConnect to a ZeroTier network to view Planet / Moon / Leaf peers and latency';

  @override
  String get peersEmptyFiltered => 'No peers match the current filter';

  @override
  String copiedPeerAddr(String addr) {
    return 'Copied peer address: $addr';
  }

  @override
  String get moonRelayTitle => 'Moon Relay Servers';

  @override
  String get moonRelayDesc =>
      'Enter a 10-digit World ID / Seed or import a .moon file to accelerate NAT traversal and relay connectivity';

  @override
  String get moonAddManual => 'Add ID Manually';

  @override
  String get moonImportFile => 'Import .moon';

  @override
  String get moonEmpty => 'No Moon servers added';

  @override
  String get moonSourceFile => 'Source: local .moon file';

  @override
  String get moonSourceManual => 'Source: manual orbit';

  @override
  String get moonDialogTitle => 'Add Moon';

  @override
  String get moonWorldIdLabel => 'World ID (10-digit hex)';

  @override
  String get moonWorldIdHint => 'e.g. 1a2b3c4d5e';

  @override
  String get moonSeedLabel => 'Seed Node ID (defaults to World ID)';

  @override
  String get moonSeedHint => 'Optional, 10-digit hex';

  @override
  String get moonRemarkLabel => 'Label (optional)';

  @override
  String get moonRemarkHint => 'e.g. Relay Moon';

  @override
  String get moonRemoveTitle => 'Remove Moon';

  @override
  String moonRemoveMsg(String id) {
    return 'Disconnect and remove Moon $id?';
  }

  @override
  String get planetConfigSection => 'Planet Configuration';

  @override
  String get planetUseCustom => 'Use Custom Planet';

  @override
  String get planetCustomEnabledFallback => 'Local custom planet file enabled';

  @override
  String get planetOfficialDesc => 'Using ZeroTier official default Planet';

  @override
  String get planetImportLocal => 'Import Planet from Local File';

  @override
  String get planetImportLocalDesc => 'Pick a custom planet binary file';

  @override
  String get planetDownloadUrl => 'Download Planet from URL';

  @override
  String get planetDownloadUrlDesc =>
      'Fetch and apply directly from an http:// or https:// URL';

  @override
  String get planetTipTitle => 'About Custom Planet';

  @override
  String get planetTipDesc =>
      'Switching or updating the custom Planet file automatically reloads the native ZeroTier node. Make sure your controller uses the same planet configuration.';

  @override
  String get planetUrlDialogTitle => 'Download Planet from URL';

  @override
  String get downloadAndEnable => 'Download & Enable';

  @override
  String get planetUrlLabel => 'Planet Download URL';

  @override
  String get latencyMeasuring => 'Measuring';

  @override
  String get pathDirect => 'Direct path';

  @override
  String get pathRelay => 'Relay path';

  @override
  String pathCount(int count) {
    return '($count paths)';
  }

  @override
  String tilesSubtitle(int enabled, int max) {
    return '$enabled / $max slots enabled';
  }

  @override
  String get tilesIntroTitle => 'Multi-Network Quick Switching';

  @override
  String tilesIntroDesc(int max) {
    return 'Create up to $max independent Quick Settings tiles for your networks';
  }

  @override
  String get tilesCreateNew => 'Create Quick Tile';

  @override
  String get tilesEmptyNoNet =>
      'No networks available\nJoin a ZeroTier network first, then bind a Quick Settings tile';

  @override
  String get tilesEmptyNone =>
      'No Quick Settings tiles created yet\nTap above to bind a tile to a network';

  @override
  String get tilesGoJoin => 'Join Network';

  @override
  String tilesSlotHeader(int slot, String label) {
    return 'Slot #$slot · $label';
  }

  @override
  String get tilesSlotActive => 'Currently connected';

  @override
  String get tilesSlotStandby => 'Standby (tap tile to connect or switch)';

  @override
  String get tilesAddToQs => 'Add to Quick Settings';

  @override
  String get tilesBindDialogTitle => 'Bind Quick Settings Tile';

  @override
  String get tilesBindConfirm => 'Bind & Add';

  @override
  String get tilesSelectNetwork => 'Select network to bind';

  @override
  String get tilesLabelOptional => 'Tile Label (optional)';

  @override
  String get tilesLabelHint => 'e.g. Home LAN / Office';

  @override
  String get tilesRenameTitle => 'Edit Tile Label';

  @override
  String get tilesRenameLabel => 'Quick Tile Name';

  @override
  String get tilesRenameHint => 'Leave blank to use network name';

  @override
  String get tilesRemoveTitle => 'Remove Quick Tile';

  @override
  String tilesRemoveMsg(int slot) {
    return 'Disable and remove Quick Tile slot #$slot? The network itself will not be deleted.';
  }

  @override
  String get uiStyleTitle => 'UI Style';

  @override
  String get uiStyleMaterialYou => 'Material You';

  @override
  String get uiStyleDesc => 'Extensible style engine (Material You enabled)';

  @override
  String get themeMode => 'Theme Mode';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get pureBlackMode => 'Pure Black Mode';

  @override
  String get standard => 'Standard';

  @override
  String get pureBlack => 'Pure Black';

  @override
  String get themeColor => 'Theme Color';

  @override
  String get followSystemColor => 'Follow system';

  @override
  String get colorStyle => 'Color Style';

  @override
  String get colorStyleVivid => 'Vivid';

  @override
  String get colorStyleTinted => 'Tinted';

  @override
  String get colorStyleSoft => 'Soft';

  @override
  String get colorStyleMonochrome => 'Monochrome';

  @override
  String get colorGrid => 'Grid';

  @override
  String get colorSpectrum => 'Spectrum';

  @override
  String get colorHue => 'Hue';

  @override
  String get colorSaturation => 'Saturation';

  @override
  String get colorBrightness => 'Brightness';

  @override
  String get colorSliders => 'Sliders';

  @override
  String get systemAccent => 'System accent';

  @override
  String get pinWindow => 'Always on top';

  @override
  String get unpinWindow => 'Unpin';

  @override
  String get customColorTitle => 'Custom Color';

  @override
  String get hexColorHint => 'e.g. #386A20';

  @override
  String get navigationBarStyle => 'Bottom bar';

  @override
  String get floating => 'Floating';

  @override
  String get docked => 'Fixed';

  @override
  String get tabAnimation => 'Tab Animation';

  @override
  String get slide => 'Slide';

  @override
  String get fade => 'Fade';

  @override
  String get liquidGlass => 'Liquid Glass';

  @override
  String get none => 'None';

  @override
  String get ultra => 'Ultra';

  @override
  String get fontScale => 'Text Scale';

  @override
  String get fontScaleFollowSystem => 'Follow system';

  @override
  String get msgInvalidNetworkId =>
      'Please enter a valid 16-digit hexadecimal Network ID';

  @override
  String get msgDnsEmpty =>
      'Please enter at least one DNS server address in Custom DNS mode';

  @override
  String get msgInvalidIpv4Dns => 'Invalid IPv4 DNS address';

  @override
  String get msgInvalidIpv6Dns => 'Invalid IPv6 DNS address';

  @override
  String msgNetworkSaved(String id) {
    return 'Saved network $id';
  }

  @override
  String get msgConfigReapplied =>
      'Configuration updated and reapplied to active tunnel';

  @override
  String get msgConfigSaved => 'Network configuration saved';

  @override
  String get msgNetworkDeleted => 'Network deleted';

  @override
  String get msgRefreshingPeers => 'Refreshing peers and paths';

  @override
  String get msgInvalidMoonId =>
      'Please enter a valid 10-digit hexadecimal Moon World ID / Seed';

  @override
  String msgMoonAdded(String id) {
    return 'Added Moon $id';
  }

  @override
  String msgMoonImported(String id) {
    return 'Imported and orbited Moon $id';
  }

  @override
  String msgMoonRemoved(String id) {
    return 'Removed Moon $id';
  }

  @override
  String get msgPlanetImported =>
      'Imported custom Planet; takes effect after reload or reconnect';

  @override
  String get msgPlanetUrlInvalid =>
      'Please enter a Planet URL starting with http:// or https://';

  @override
  String get msgPlanetDownloaded => 'Custom Planet downloaded and enabled';

  @override
  String get msgPlanetMissing =>
      'No custom Planet imported yet; pick a file or download from URL first';

  @override
  String get msgPlanetSwitchedCustom => 'Switched to custom Planet';

  @override
  String get msgPlanetSwitchedOfficial => 'Restored official default Planet';

  @override
  String get msgIdentityReset => 'Node identity reset; regenerating Node ID';

  @override
  String get msgRecentsHidden => 'Hidden from Recents';

  @override
  String get msgRecentsShown => 'Restored visibility in Recents';

  @override
  String get msgCellularEnabled => 'Cellular data enabled for ZeroTier';

  @override
  String get msgCellularDisabled => 'Restricted ZeroTier to unmetered networks';

  @override
  String get msgIpv6Disabled => 'Virtual interface IPv6 disabled';

  @override
  String get msgIpv6Enabled => 'Virtual interface IPv6 enabled';

  @override
  String get msgConnCheckDisabled => 'Connectivity check disabled';

  @override
  String get msgConnCheckEnabled => 'Connectivity check enabled';

  @override
  String get msgAutostartEnabled => 'Launch at startup enabled';

  @override
  String get msgAutostartDisabled => 'Launch at startup disabled';

  @override
  String get msgDefaultNetworkUpdated => 'Default auto-run network updated';
}
