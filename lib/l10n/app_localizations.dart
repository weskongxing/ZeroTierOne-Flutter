import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @predictiveBack.
  ///
  /// In en, this message translates to:
  /// **'Predictive back gesture'**
  String get predictiveBack;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ZeroTier One'**
  String get appName;

  /// No description provided for @tabNetworks.
  ///
  /// In en, this message translates to:
  /// **'Networks'**
  String get tabNetworks;

  /// No description provided for @tabPeers.
  ///
  /// In en, this message translates to:
  /// **'Peers'**
  String get tabPeers;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noSearchResults;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @dialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get dialog;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Theme style, liquid glass & navigation'**
  String get appearanceDesc;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get languageSystem;

  /// No description provided for @quickTilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Settings Tiles'**
  String get quickTilesTitle;

  /// No description provided for @quickTilesSummary.
  ///
  /// In en, this message translates to:
  /// **'{enabled} / {max} tiles enabled'**
  String quickTilesSummary(int enabled, int max);

  /// No description provided for @sectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get sectionApp;

  /// No description provided for @sectionNetworkSettings.
  ///
  /// In en, this message translates to:
  /// **'Network Settings'**
  String get sectionNetworkSettings;

  /// No description provided for @sectionBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get sectionBackground;

  /// No description provided for @sectionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sectionOther;

  /// No description provided for @localNodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Local ZeroTier Node'**
  String get localNodeLabel;

  /// No description provided for @waitingGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get waitingGenerate;

  /// No description provided for @copiedNodeId.
  ///
  /// In en, this message translates to:
  /// **'Copied Node ID: {id}'**
  String copiedNodeId(String id);

  /// No description provided for @settingsNodeMeta.
  ///
  /// In en, this message translates to:
  /// **'Core v{coreVersion} · {state} · {count} joined'**
  String settingsNodeMeta(String coreVersion, String state, int count);

  /// No description provided for @vpnConnected.
  ///
  /// In en, this message translates to:
  /// **'VPN Connected'**
  String get vpnConnected;

  /// No description provided for @vpnConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get vpnConnecting;

  /// No description provided for @vpnError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get vpnError;

  /// No description provided for @vpnDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get vpnDisconnected;

  /// No description provided for @useCellularTitle.
  ///
  /// In en, this message translates to:
  /// **'Use Cellular Data'**
  String get useCellularTitle;

  /// No description provided for @useCellularDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow maintaining ZeroTier tunnel over mobile networks'**
  String get useCellularDesc;

  /// No description provided for @disableIpv6Title.
  ///
  /// In en, this message translates to:
  /// **'Disable Virtual IPv6'**
  String get disableIpv6Title;

  /// No description provided for @disableIpv6Desc.
  ///
  /// In en, this message translates to:
  /// **'Assign and route IPv4 traffic only on the virtual interface'**
  String get disableIpv6Desc;

  /// No description provided for @disableConnCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable Connectivity Check'**
  String get disableConnCheckTitle;

  /// No description provided for @disableConnCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Do not check for network connectivity before trying to connect to ZeroTier'**
  String get disableConnCheckDesc;

  /// No description provided for @resetIdentityTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Node Identity'**
  String get resetIdentityTitle;

  /// No description provided for @resetIdentityDesc.
  ///
  /// In en, this message translates to:
  /// **'Delete local keypair files and generate a new 10-digit Node ID'**
  String get resetIdentityDesc;

  /// No description provided for @resetIdentityDialogMsg.
  ///
  /// In en, this message translates to:
  /// **'Resetting deletes identity.public and identity.secret and generates a brand new 10-digit Node ID. All private networks will need to re-authorize this node. Continue?'**
  String get resetIdentityDialogMsg;

  /// No description provided for @resetIdentityConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetIdentityConfirm;

  /// No description provided for @hideRecentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide Recents Card'**
  String get hideRecentsTitle;

  /// No description provided for @hideRecentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide app card from system Recents'**
  String get hideRecentsDesc;

  /// No description provided for @keepAliveTitle.
  ///
  /// In en, this message translates to:
  /// **'Background Keep-Alive'**
  String get keepAliveTitle;

  /// No description provided for @keepAliveDescIgnoring.
  ///
  /// In en, this message translates to:
  /// **'Battery optimization ignored; tap to open battery management'**
  String get keepAliveDescIgnoring;

  /// No description provided for @keepAliveDescDefault.
  ///
  /// In en, this message translates to:
  /// **'Open system battery management'**
  String get keepAliveDescDefault;

  /// No description provided for @desktopAutostartTitle.
  ///
  /// In en, this message translates to:
  /// **'Launch at Startup'**
  String get desktopAutostartTitle;

  /// No description provided for @desktopAutostartDesc.
  ///
  /// In en, this message translates to:
  /// **'Start ZeroTier One automatically when signing in'**
  String get desktopAutostartDesc;

  /// No description provided for @desktopSilentLaunchTitle.
  ///
  /// In en, this message translates to:
  /// **'Silent Launch to Tray'**
  String get desktopSilentLaunchTitle;

  /// No description provided for @desktopSilentLaunchDesc.
  ///
  /// In en, this message translates to:
  /// **'Hide main window into system tray on startup'**
  String get desktopSilentLaunchDesc;

  /// No description provided for @desktopMinimizeToTrayTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimize to Tray on Close'**
  String get desktopMinimizeToTrayTitle;

  /// No description provided for @desktopMinimizeToTrayDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep running in system tray when closing the main window'**
  String get desktopMinimizeToTrayDesc;

  /// No description provided for @desktopAutoRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-Run After Launch'**
  String get desktopAutoRunTitle;

  /// No description provided for @desktopAutoRunDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically connect to the default or last active network when client opens'**
  String get desktopAutoRunDesc;

  /// No description provided for @desktopDefaultNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Default Auto-Run Network'**
  String get desktopDefaultNetworkTitle;

  /// No description provided for @desktopDefaultNetworkAuto.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get desktopDefaultNetworkAuto;

  /// No description provided for @desktopDefaultNetworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Connected automatically when Auto-Run is enabled'**
  String get desktopDefaultNetworkDesc;

  /// No description provided for @desktopSetAsDefaultNetwork.
  ///
  /// In en, this message translates to:
  /// **'Set as Default Auto-Run Network'**
  String get desktopSetAsDefaultNetwork;

  /// No description provided for @desktopSetAsDefaultNetworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Prioritize this network when client auto-runs on launch'**
  String get desktopSetAsDefaultNetworkDesc;

  /// No description provided for @tagDefaultAutoRun.
  ///
  /// In en, this message translates to:
  /// **'Default Auto-Run'**
  String get tagDefaultAutoRun;

  /// No description provided for @trayShowWindow.
  ///
  /// In en, this message translates to:
  /// **'Show Window'**
  String get trayShowWindow;

  /// No description provided for @trayConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get trayConnect;

  /// No description provided for @trayDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get trayDisconnect;

  /// No description provided for @traySwitchNetwork.
  ///
  /// In en, this message translates to:
  /// **'Switch Network'**
  String get traySwitchNetwork;

  /// No description provided for @trayAutostart.
  ///
  /// In en, this message translates to:
  /// **'Launch at Startup'**
  String get trayAutostart;

  /// No description provided for @trayExit.
  ///
  /// In en, this message translates to:
  /// **'Exit ZeroTier One'**
  String get trayExit;

  /// No description provided for @aboutRowDesc.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · Open source licenses'**
  String aboutRowDesc(String version);

  /// No description provided for @aboutAttributionTitle.
  ///
  /// In en, this message translates to:
  /// **'Upstream & Open Source'**
  String get aboutAttributionTitle;

  /// No description provided for @aboutAttributionBody.
  ///
  /// In en, this message translates to:
  /// **'Powered by ZeroTier One native core (v1.12.2) with FlClash prism_ui Liquid Glass design system and Material You dynamic theming. Licensed under GPL-3.0.'**
  String get aboutAttributionBody;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @coreVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'ZeroTier Core v{version}'**
  String coreVersionLabel(String version);

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @nodePrefix.
  ///
  /// In en, this message translates to:
  /// **'Node {id}'**
  String nodePrefix(String id);

  /// No description provided for @nodeInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing node'**
  String get nodeInitializing;

  /// No description provided for @stateOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get stateOnline;

  /// No description provided for @stateConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get stateConnecting;

  /// No description provided for @stateError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get stateError;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stateReady;

  /// No description provided for @stateOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get stateOffline;

  /// No description provided for @networksEmptyMsg.
  ///
  /// In en, this message translates to:
  /// **'No ZeroTier networks yet\nTap above to enter a 16-digit Network ID'**
  String get networksEmptyMsg;

  /// No description provided for @joinedNetworksHeader.
  ///
  /// In en, this message translates to:
  /// **'Joined Networks ({count})'**
  String joinedNetworksHeader(int count);

  /// No description provided for @detailPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Network Details'**
  String get detailPlaceholderTitle;

  /// No description provided for @detailPlaceholderDesc.
  ///
  /// In en, this message translates to:
  /// **'Join and select any ZeroTier network on the left to view assigned IPs, virtual MAC, managed routes, and custom DNS'**
  String get detailPlaceholderDesc;

  /// No description provided for @heroConnected.
  ///
  /// In en, this message translates to:
  /// **'Tunnel Connected'**
  String get heroConnected;

  /// No description provided for @heroConnecting.
  ///
  /// In en, this message translates to:
  /// **'Handshaking & connecting...'**
  String get heroConnecting;

  /// No description provided for @heroError.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get heroError;

  /// No description provided for @heroDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not Connected'**
  String get heroDisconnected;

  /// No description provided for @localNodeId.
  ///
  /// In en, this message translates to:
  /// **'Local Node ID'**
  String get localNodeId;

  /// No description provided for @copyId.
  ///
  /// In en, this message translates to:
  /// **'Copy ID'**
  String get copyId;

  /// No description provided for @peersCountMeta.
  ///
  /// In en, this message translates to:
  /// **'Peers {count}'**
  String peersCountMeta(int count);

  /// No description provided for @planetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Planet'**
  String get planetCustom;

  /// No description provided for @planetOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official Planet'**
  String get planetOfficial;

  /// No description provided for @joinNetwork.
  ///
  /// In en, this message translates to:
  /// **'Join Network'**
  String get joinNetwork;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connectingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connectingEllipsis;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @tagDefaultRoute.
  ///
  /// In en, this message translates to:
  /// **'Default Route'**
  String get tagDefaultRoute;

  /// No description provided for @tagNetworkDns.
  ///
  /// In en, this message translates to:
  /// **'Network DNS'**
  String get tagNetworkDns;

  /// No description provided for @tagCustomDns.
  ///
  /// In en, this message translates to:
  /// **'Custom DNS'**
  String get tagCustomDns;

  /// No description provided for @tagQuickTile.
  ///
  /// In en, this message translates to:
  /// **'Quick Tile #{slot}'**
  String tagQuickTile(int slot);

  /// No description provided for @statusOk.
  ///
  /// In en, this message translates to:
  /// **'OK · Authorized'**
  String get statusOk;

  /// No description provided for @statusRequestingConfig.
  ///
  /// In en, this message translates to:
  /// **'Requesting Configuration'**
  String get statusRequestingConfig;

  /// No description provided for @statusAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access Denied'**
  String get statusAccessDenied;

  /// No description provided for @statusNotFound.
  ///
  /// In en, this message translates to:
  /// **'Network Not Found'**
  String get statusNotFound;

  /// No description provided for @statusPortError.
  ///
  /// In en, this message translates to:
  /// **'Port Error'**
  String get statusPortError;

  /// No description provided for @statusClientTooOld.
  ///
  /// In en, this message translates to:
  /// **'Client Too Old'**
  String get statusClientTooOld;

  /// No description provided for @statusAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication Required'**
  String get statusAuthRequired;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown Status'**
  String get statusUnknown;

  /// No description provided for @networkIdHint.
  ///
  /// In en, this message translates to:
  /// **'16-digit hexadecimal Network ID'**
  String get networkIdHint;

  /// No description provided for @pasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get pasteFromClipboard;

  /// No description provided for @clipboardNoHex.
  ///
  /// In en, this message translates to:
  /// **'No hexadecimal text found in clipboard'**
  String get clipboardNoHex;

  /// No description provided for @scanQrShort.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQrShort;

  /// No description provided for @scanQrImageShort.
  ///
  /// In en, this message translates to:
  /// **'QR Image'**
  String get scanQrImageShort;

  /// No description provided for @scanQrFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Clipboard QR'**
  String get scanQrFromClipboard;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan Network QR Code'**
  String get scanQrCode;

  /// No description provided for @qrScanHint.
  ///
  /// In en, this message translates to:
  /// **'Align the ZeroTier network QR code within the frame'**
  String get qrScanHint;

  /// No description provided for @qrPickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose QR Image'**
  String get qrPickFromGallery;

  /// No description provided for @qrToggleFlash.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get qrToggleFlash;

  /// No description provided for @qrInvalidNetworkId.
  ///
  /// In en, this message translates to:
  /// **'No valid 16-digit ZeroTier Network ID found'**
  String get qrInvalidNetworkId;

  /// No description provided for @qrNotFoundInImage.
  ///
  /// In en, this message translates to:
  /// **'No QR code detected in this image'**
  String get qrNotFoundInImage;

  /// No description provided for @qrNoImageInClipboard.
  ///
  /// In en, this message translates to:
  /// **'No image found in clipboard'**
  String get qrNoImageInClipboard;

  /// No description provided for @qrScannedId.
  ///
  /// In en, this message translates to:
  /// **'Scanned Network ID: {id}'**
  String qrScannedId(String id);

  /// No description provided for @sectionConnectRoute.
  ///
  /// In en, this message translates to:
  /// **'Connection & Routing'**
  String get sectionConnectRoute;

  /// No description provided for @connectImmediatelyTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Immediately'**
  String get connectImmediatelyTitle;

  /// No description provided for @connectImmediatelyDesc.
  ///
  /// In en, this message translates to:
  /// **'Start ZeroTier tunnel right after saving this network'**
  String get connectImmediatelyDesc;

  /// No description provided for @defaultRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Global Route'**
  String get defaultRouteTitle;

  /// No description provided for @defaultRouteDesc.
  ///
  /// In en, this message translates to:
  /// **'Route all default traffic via ZeroTier managed default route'**
  String get defaultRouteDesc;

  /// No description provided for @sectionDns.
  ///
  /// In en, this message translates to:
  /// **'DNS Settings'**
  String get sectionDns;

  /// No description provided for @dnsModeTitle.
  ///
  /// In en, this message translates to:
  /// **'DNS Mode'**
  String get dnsModeTitle;

  /// No description provided for @dnsModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose DNS resolution mode for this virtual network'**
  String get dnsModeDesc;

  /// No description provided for @dnsModeNone.
  ///
  /// In en, this message translates to:
  /// **'Do not use ZeroTier DNS'**
  String get dnsModeNone;

  /// No description provided for @networkDnsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No DNS servers were provided. macOS will keep using its current DNS settings.'**
  String get networkDnsUnavailable;

  /// No description provided for @dnsModeNetwork.
  ///
  /// In en, this message translates to:
  /// **'Use Network DNS'**
  String get dnsModeNetwork;

  /// No description provided for @dnsModeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom DNS Servers'**
  String get dnsModeCustom;

  /// No description provided for @customDnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom DNS Servers'**
  String get customDnsTitle;

  /// No description provided for @dnsV4Primary.
  ///
  /// In en, this message translates to:
  /// **'Primary IPv4 DNS'**
  String get dnsV4Primary;

  /// No description provided for @dnsV4SecondaryOpt.
  ///
  /// In en, this message translates to:
  /// **'Secondary IPv4 DNS (optional)'**
  String get dnsV4SecondaryOpt;

  /// No description provided for @dnsV6PrimaryOpt.
  ///
  /// In en, this message translates to:
  /// **'Primary IPv6 DNS (optional)'**
  String get dnsV6PrimaryOpt;

  /// No description provided for @dnsV6SecondaryOpt.
  ///
  /// In en, this message translates to:
  /// **'Secondary IPv6 DNS (optional)'**
  String get dnsV6SecondaryOpt;

  /// No description provided for @joinAndConnect.
  ///
  /// In en, this message translates to:
  /// **'Join & Connect'**
  String get joinAndConnect;

  /// No description provided for @saveNetwork.
  ///
  /// In en, this message translates to:
  /// **'Save Network'**
  String get saveNetwork;

  /// No description provided for @networkDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Network Details'**
  String get networkDetailTitle;

  /// No description provided for @deleteNetwork.
  ///
  /// In en, this message translates to:
  /// **'Delete Network'**
  String get deleteNetwork;

  /// No description provided for @deleteNetworkConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Delete network \"{name}\"? Any bound Quick Settings tile slot will also be released.'**
  String deleteNetworkConfirmMsg(String name);

  /// No description provided for @networkNotExist.
  ///
  /// In en, this message translates to:
  /// **'Network no longer exists'**
  String get networkNotExist;

  /// No description provided for @copiedLabelValue.
  ///
  /// In en, this message translates to:
  /// **'Copied {label}: {value}'**
  String copiedLabelValue(String label, String value);

  /// No description provided for @detailStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected · {status}'**
  String detailStatusConnected(String status);

  /// No description provided for @detailStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Establishing tunnel...'**
  String get detailStatusConnecting;

  /// No description provided for @detailStatusOtherActive.
  ///
  /// In en, this message translates to:
  /// **'Another network is active; tap below to switch to this network'**
  String get detailStatusOtherActive;

  /// No description provided for @detailStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get detailStatusDisconnected;

  /// No description provided for @switchToNetwork.
  ///
  /// In en, this message translates to:
  /// **'Switch to Network'**
  String get switchToNetwork;

  /// No description provided for @connectNetwork.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectNetwork;

  /// No description provided for @sectionTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Live Telemetry'**
  String get sectionTelemetry;

  /// No description provided for @telemetryStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get telemetryStatus;

  /// No description provided for @telemetryType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get telemetryType;

  /// No description provided for @telemetryMac.
  ///
  /// In en, this message translates to:
  /// **'Virtual MAC'**
  String get telemetryMac;

  /// No description provided for @telemetryMtuFlags.
  ///
  /// In en, this message translates to:
  /// **'MTU / Broadcast / Bridge'**
  String get telemetryMtuFlags;

  /// No description provided for @telemetryMtuSummary.
  ///
  /// In en, this message translates to:
  /// **'MTU {mtu} · Broadcast {broadcast} · Bridge {bridge}'**
  String telemetryMtuSummary(int mtu, String broadcast, String bridge);

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @telemetryAssignedIp.
  ///
  /// In en, this message translates to:
  /// **'Assigned Virtual IPs'**
  String get telemetryAssignedIp;

  /// No description provided for @waitingControllerIp.
  ///
  /// In en, this message translates to:
  /// **'Waiting for controller'**
  String get waitingControllerIp;

  /// No description provided for @telemetryRoutes.
  ///
  /// In en, this message translates to:
  /// **'Managed Routes ({count})'**
  String telemetryRoutes(int count);

  /// No description provided for @noManagedRoutes.
  ///
  /// In en, this message translates to:
  /// **'No managed routes'**
  String get noManagedRoutes;

  /// No description provided for @telemetryNetworkDns.
  ///
  /// In en, this message translates to:
  /// **'Network DNS'**
  String get telemetryNetworkDns;

  /// No description provided for @dnsSearchDomain.
  ///
  /// In en, this message translates to:
  /// **'Domain: {domain}'**
  String dnsSearchDomain(String domain);

  /// No description provided for @sectionNetworkConfig.
  ///
  /// In en, this message translates to:
  /// **'Network Configuration'**
  String get sectionNetworkConfig;

  /// No description provided for @defaultRouteDetailDesc.
  ///
  /// In en, this message translates to:
  /// **'Forward traffic through ZeroTier managed 0.0.0.0/0 exit route'**
  String get defaultRouteDetailDesc;

  /// No description provided for @dnsResolveMode.
  ///
  /// In en, this message translates to:
  /// **'DNS Resolution Mode'**
  String get dnsResolveMode;

  /// No description provided for @saveNetworkConfig.
  ///
  /// In en, this message translates to:
  /// **'Save Configuration'**
  String get saveNetworkConfig;

  /// No description provided for @tileBoundSlot.
  ///
  /// In en, this message translates to:
  /// **'Bound Tile Slot #{slot}'**
  String tileBoundSlot(int slot);

  /// No description provided for @tileBoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap to request adding to system Quick Settings'**
  String get tileBoundDesc;

  /// No description provided for @tileCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Quick Settings Tile'**
  String get tileCreateTitle;

  /// No description provided for @tileCreateDesc.
  ///
  /// In en, this message translates to:
  /// **'Assign an independent Quick Settings tile slot'**
  String get tileCreateDesc;

  /// No description provided for @sectionQrCode.
  ///
  /// In en, this message translates to:
  /// **'Network QR Code'**
  String get sectionQrCode;

  /// No description provided for @qrCodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan with ZeroTier One to join this network'**
  String get qrCodeDesc;

  /// No description provided for @refreshPeers.
  ///
  /// In en, this message translates to:
  /// **'Refresh Peers'**
  String get refreshPeers;

  /// No description provided for @peersSubtabOnline.
  ///
  /// In en, this message translates to:
  /// **'Online Peers'**
  String get peersSubtabOnline;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @peersEmptyNoActive.
  ///
  /// In en, this message translates to:
  /// **'No active peers discovered\nConnect to a ZeroTier network to view Planet / Moon / Leaf peers and latency'**
  String get peersEmptyNoActive;

  /// No description provided for @peersEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No peers match the current filter'**
  String get peersEmptyFiltered;

  /// No description provided for @copiedPeerAddr.
  ///
  /// In en, this message translates to:
  /// **'Copied peer address: {addr}'**
  String copiedPeerAddr(String addr);

  /// No description provided for @moonRelayTitle.
  ///
  /// In en, this message translates to:
  /// **'Moon Relay Servers'**
  String get moonRelayTitle;

  /// No description provided for @moonRelayDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit World ID / Seed or import a .moon file to accelerate NAT traversal and relay connectivity'**
  String get moonRelayDesc;

  /// No description provided for @moonAddManual.
  ///
  /// In en, this message translates to:
  /// **'Add ID Manually'**
  String get moonAddManual;

  /// No description provided for @moonImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import .moon'**
  String get moonImportFile;

  /// No description provided for @moonEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Moon servers added'**
  String get moonEmpty;

  /// No description provided for @moonSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Source: local .moon file'**
  String get moonSourceFile;

  /// No description provided for @moonSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Source: manual orbit'**
  String get moonSourceManual;

  /// No description provided for @moonDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Moon'**
  String get moonDialogTitle;

  /// No description provided for @moonWorldIdLabel.
  ///
  /// In en, this message translates to:
  /// **'World ID (10-digit hex)'**
  String get moonWorldIdLabel;

  /// No description provided for @moonWorldIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1a2b3c4d5e'**
  String get moonWorldIdHint;

  /// No description provided for @moonSeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Seed Node ID (defaults to World ID)'**
  String get moonSeedLabel;

  /// No description provided for @moonSeedHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, 10-digit hex'**
  String get moonSeedHint;

  /// No description provided for @moonRemarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get moonRemarkLabel;

  /// No description provided for @moonRemarkHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Relay Moon'**
  String get moonRemarkHint;

  /// No description provided for @moonRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Moon'**
  String get moonRemoveTitle;

  /// No description provided for @moonRemoveMsg.
  ///
  /// In en, this message translates to:
  /// **'Disconnect and remove Moon {id}?'**
  String moonRemoveMsg(String id);

  /// No description provided for @planetConfigSection.
  ///
  /// In en, this message translates to:
  /// **'Planet Configuration'**
  String get planetConfigSection;

  /// No description provided for @planetUseCustom.
  ///
  /// In en, this message translates to:
  /// **'Use Custom Planet'**
  String get planetUseCustom;

  /// No description provided for @planetCustomEnabledFallback.
  ///
  /// In en, this message translates to:
  /// **'Local custom planet file enabled'**
  String get planetCustomEnabledFallback;

  /// No description provided for @planetOfficialDesc.
  ///
  /// In en, this message translates to:
  /// **'Using ZeroTier official default Planet'**
  String get planetOfficialDesc;

  /// No description provided for @planetImportLocal.
  ///
  /// In en, this message translates to:
  /// **'Import Planet from Local File'**
  String get planetImportLocal;

  /// No description provided for @planetImportLocalDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick a custom planet binary file'**
  String get planetImportLocalDesc;

  /// No description provided for @planetDownloadUrl.
  ///
  /// In en, this message translates to:
  /// **'Download Planet from URL'**
  String get planetDownloadUrl;

  /// No description provided for @planetDownloadUrlDesc.
  ///
  /// In en, this message translates to:
  /// **'Fetch and apply directly from an http:// or https:// URL'**
  String get planetDownloadUrlDesc;

  /// No description provided for @planetTipTitle.
  ///
  /// In en, this message translates to:
  /// **'About Custom Planet'**
  String get planetTipTitle;

  /// No description provided for @planetTipDesc.
  ///
  /// In en, this message translates to:
  /// **'Switching or updating the custom Planet file automatically reloads the native ZeroTier node. Make sure your controller uses the same planet configuration.'**
  String get planetTipDesc;

  /// No description provided for @planetUrlDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Planet from URL'**
  String get planetUrlDialogTitle;

  /// No description provided for @downloadAndEnable.
  ///
  /// In en, this message translates to:
  /// **'Download & Enable'**
  String get downloadAndEnable;

  /// No description provided for @planetUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Planet Download URL'**
  String get planetUrlLabel;

  /// No description provided for @latencyMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring'**
  String get latencyMeasuring;

  /// No description provided for @pathDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct path'**
  String get pathDirect;

  /// No description provided for @pathRelay.
  ///
  /// In en, this message translates to:
  /// **'Relay path'**
  String get pathRelay;

  /// No description provided for @pathCount.
  ///
  /// In en, this message translates to:
  /// **'({count} paths)'**
  String pathCount(int count);

  /// No description provided for @tilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{enabled} / {max} slots enabled'**
  String tilesSubtitle(int enabled, int max);

  /// No description provided for @tilesIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-Network Quick Switching'**
  String get tilesIntroTitle;

  /// No description provided for @tilesIntroDesc.
  ///
  /// In en, this message translates to:
  /// **'Create up to {max} independent Quick Settings tiles for your networks'**
  String tilesIntroDesc(int max);

  /// No description provided for @tilesCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create Quick Tile'**
  String get tilesCreateNew;

  /// No description provided for @tilesEmptyNoNet.
  ///
  /// In en, this message translates to:
  /// **'No networks available\nJoin a ZeroTier network first, then bind a Quick Settings tile'**
  String get tilesEmptyNoNet;

  /// No description provided for @tilesEmptyNone.
  ///
  /// In en, this message translates to:
  /// **'No Quick Settings tiles created yet\nTap above to bind a tile to a network'**
  String get tilesEmptyNone;

  /// No description provided for @tilesGoJoin.
  ///
  /// In en, this message translates to:
  /// **'Join Network'**
  String get tilesGoJoin;

  /// No description provided for @tilesSlotHeader.
  ///
  /// In en, this message translates to:
  /// **'Slot #{slot} · {label}'**
  String tilesSlotHeader(int slot, String label);

  /// No description provided for @tilesSlotActive.
  ///
  /// In en, this message translates to:
  /// **'Currently connected'**
  String get tilesSlotActive;

  /// No description provided for @tilesSlotStandby.
  ///
  /// In en, this message translates to:
  /// **'Standby (tap tile to connect or switch)'**
  String get tilesSlotStandby;

  /// No description provided for @tilesAddToQs.
  ///
  /// In en, this message translates to:
  /// **'Add to Quick Settings'**
  String get tilesAddToQs;

  /// No description provided for @tilesBindDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Bind Quick Settings Tile'**
  String get tilesBindDialogTitle;

  /// No description provided for @tilesBindConfirm.
  ///
  /// In en, this message translates to:
  /// **'Bind & Add'**
  String get tilesBindConfirm;

  /// No description provided for @tilesSelectNetwork.
  ///
  /// In en, this message translates to:
  /// **'Select network to bind'**
  String get tilesSelectNetwork;

  /// No description provided for @tilesLabelOptional.
  ///
  /// In en, this message translates to:
  /// **'Tile Label (optional)'**
  String get tilesLabelOptional;

  /// No description provided for @tilesLabelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home LAN / Office'**
  String get tilesLabelHint;

  /// No description provided for @tilesRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tile Label'**
  String get tilesRenameTitle;

  /// No description provided for @tilesRenameLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Tile Name'**
  String get tilesRenameLabel;

  /// No description provided for @tilesRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to use network name'**
  String get tilesRenameHint;

  /// No description provided for @tilesRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Quick Tile'**
  String get tilesRemoveTitle;

  /// No description provided for @tilesRemoveMsg.
  ///
  /// In en, this message translates to:
  /// **'Disable and remove Quick Tile slot #{slot}? The network itself will not be deleted.'**
  String tilesRemoveMsg(int slot);

  /// No description provided for @uiStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'UI Style'**
  String get uiStyleTitle;

  /// No description provided for @uiStyleMaterialYou.
  ///
  /// In en, this message translates to:
  /// **'Material You'**
  String get uiStyleMaterialYou;

  /// No description provided for @uiStyleDesc.
  ///
  /// In en, this message translates to:
  /// **'Extensible style engine (Material You enabled)'**
  String get uiStyleDesc;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get themeMode;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @pureBlackMode.
  ///
  /// In en, this message translates to:
  /// **'Pure Black Mode'**
  String get pureBlackMode;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @pureBlack.
  ///
  /// In en, this message translates to:
  /// **'Pure Black'**
  String get pureBlack;

  /// No description provided for @themeColor.
  ///
  /// In en, this message translates to:
  /// **'Theme Color'**
  String get themeColor;

  /// No description provided for @followSystemColor.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get followSystemColor;

  /// No description provided for @colorStyle.
  ///
  /// In en, this message translates to:
  /// **'Color Style'**
  String get colorStyle;

  /// No description provided for @colorStyleVivid.
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get colorStyleVivid;

  /// No description provided for @colorStyleTinted.
  ///
  /// In en, this message translates to:
  /// **'Tinted'**
  String get colorStyleTinted;

  /// No description provided for @colorStyleSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get colorStyleSoft;

  /// No description provided for @colorStyleMonochrome.
  ///
  /// In en, this message translates to:
  /// **'Monochrome'**
  String get colorStyleMonochrome;

  /// No description provided for @colorGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get colorGrid;

  /// No description provided for @colorSpectrum.
  ///
  /// In en, this message translates to:
  /// **'Spectrum'**
  String get colorSpectrum;

  /// No description provided for @colorHue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get colorHue;

  /// No description provided for @colorSaturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get colorSaturation;

  /// No description provided for @colorBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get colorBrightness;

  /// No description provided for @colorSliders.
  ///
  /// In en, this message translates to:
  /// **'Sliders'**
  String get colorSliders;

  /// No description provided for @systemAccent.
  ///
  /// In en, this message translates to:
  /// **'System accent'**
  String get systemAccent;

  /// No description provided for @pinWindow.
  ///
  /// In en, this message translates to:
  /// **'Always on top'**
  String get pinWindow;

  /// No description provided for @unpinWindow.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinWindow;

  /// No description provided for @customColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Color'**
  String get customColorTitle;

  /// No description provided for @hexColorHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. #386A20'**
  String get hexColorHint;

  /// No description provided for @navigationBarStyle.
  ///
  /// In en, this message translates to:
  /// **'Bottom bar'**
  String get navigationBarStyle;

  /// No description provided for @floating.
  ///
  /// In en, this message translates to:
  /// **'Floating'**
  String get floating;

  /// No description provided for @docked.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get docked;

  /// No description provided for @tabAnimation.
  ///
  /// In en, this message translates to:
  /// **'Tab Animation'**
  String get tabAnimation;

  /// No description provided for @slide.
  ///
  /// In en, this message translates to:
  /// **'Slide'**
  String get slide;

  /// No description provided for @fade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get fade;

  /// No description provided for @liquidGlass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get liquidGlass;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @ultra.
  ///
  /// In en, this message translates to:
  /// **'Ultra'**
  String get ultra;

  /// No description provided for @fontScale.
  ///
  /// In en, this message translates to:
  /// **'Text Scale'**
  String get fontScale;

  /// No description provided for @fontScaleFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get fontScaleFollowSystem;

  /// No description provided for @msgInvalidNetworkId.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 16-digit hexadecimal Network ID'**
  String get msgInvalidNetworkId;

  /// No description provided for @msgDnsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least one DNS server address in Custom DNS mode'**
  String get msgDnsEmpty;

  /// No description provided for @msgInvalidIpv4Dns.
  ///
  /// In en, this message translates to:
  /// **'Invalid IPv4 DNS address'**
  String get msgInvalidIpv4Dns;

  /// No description provided for @msgInvalidIpv6Dns.
  ///
  /// In en, this message translates to:
  /// **'Invalid IPv6 DNS address'**
  String get msgInvalidIpv6Dns;

  /// No description provided for @msgNetworkSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved network {id}'**
  String msgNetworkSaved(String id);

  /// No description provided for @msgConfigReapplied.
  ///
  /// In en, this message translates to:
  /// **'Configuration updated and reapplied to active tunnel'**
  String get msgConfigReapplied;

  /// No description provided for @msgConfigSaved.
  ///
  /// In en, this message translates to:
  /// **'Network configuration saved'**
  String get msgConfigSaved;

  /// No description provided for @msgNetworkDeleted.
  ///
  /// In en, this message translates to:
  /// **'Network deleted'**
  String get msgNetworkDeleted;

  /// No description provided for @msgRefreshingPeers.
  ///
  /// In en, this message translates to:
  /// **'Refreshing peers and paths'**
  String get msgRefreshingPeers;

  /// No description provided for @msgInvalidMoonId.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit hexadecimal Moon World ID / Seed'**
  String get msgInvalidMoonId;

  /// No description provided for @msgMoonAdded.
  ///
  /// In en, this message translates to:
  /// **'Added Moon {id}'**
  String msgMoonAdded(String id);

  /// No description provided for @msgMoonImported.
  ///
  /// In en, this message translates to:
  /// **'Imported and orbited Moon {id}'**
  String msgMoonImported(String id);

  /// No description provided for @msgMoonRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed Moon {id}'**
  String msgMoonRemoved(String id);

  /// No description provided for @msgPlanetImported.
  ///
  /// In en, this message translates to:
  /// **'Imported custom Planet; takes effect after reload or reconnect'**
  String get msgPlanetImported;

  /// No description provided for @msgPlanetUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a Planet URL starting with http:// or https://'**
  String get msgPlanetUrlInvalid;

  /// No description provided for @msgPlanetDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Custom Planet downloaded and enabled'**
  String get msgPlanetDownloaded;

  /// No description provided for @msgPlanetMissing.
  ///
  /// In en, this message translates to:
  /// **'No custom Planet imported yet; pick a file or download from URL first'**
  String get msgPlanetMissing;

  /// No description provided for @msgPlanetSwitchedCustom.
  ///
  /// In en, this message translates to:
  /// **'Switched to custom Planet'**
  String get msgPlanetSwitchedCustom;

  /// No description provided for @msgPlanetSwitchedOfficial.
  ///
  /// In en, this message translates to:
  /// **'Restored official default Planet'**
  String get msgPlanetSwitchedOfficial;

  /// No description provided for @msgIdentityReset.
  ///
  /// In en, this message translates to:
  /// **'Node identity reset; regenerating Node ID'**
  String get msgIdentityReset;

  /// No description provided for @msgRecentsHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden from Recents'**
  String get msgRecentsHidden;

  /// No description provided for @msgRecentsShown.
  ///
  /// In en, this message translates to:
  /// **'Restored visibility in Recents'**
  String get msgRecentsShown;

  /// No description provided for @msgCellularEnabled.
  ///
  /// In en, this message translates to:
  /// **'Cellular data enabled for ZeroTier'**
  String get msgCellularEnabled;

  /// No description provided for @msgCellularDisabled.
  ///
  /// In en, this message translates to:
  /// **'Restricted ZeroTier to unmetered networks'**
  String get msgCellularDisabled;

  /// No description provided for @msgIpv6Disabled.
  ///
  /// In en, this message translates to:
  /// **'Virtual interface IPv6 disabled'**
  String get msgIpv6Disabled;

  /// No description provided for @msgIpv6Enabled.
  ///
  /// In en, this message translates to:
  /// **'Virtual interface IPv6 enabled'**
  String get msgIpv6Enabled;

  /// No description provided for @msgConnCheckDisabled.
  ///
  /// In en, this message translates to:
  /// **'Connectivity check disabled'**
  String get msgConnCheckDisabled;

  /// No description provided for @msgConnCheckEnabled.
  ///
  /// In en, this message translates to:
  /// **'Connectivity check enabled'**
  String get msgConnCheckEnabled;

  /// No description provided for @msgAutostartEnabled.
  ///
  /// In en, this message translates to:
  /// **'Launch at startup enabled'**
  String get msgAutostartEnabled;

  /// No description provided for @msgAutostartDisabled.
  ///
  /// In en, this message translates to:
  /// **'Launch at startup disabled'**
  String get msgAutostartDisabled;

  /// No description provided for @msgDefaultNetworkUpdated.
  ///
  /// In en, this message translates to:
  /// **'Default auto-run network updated'**
  String get msgDefaultNetworkUpdated;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
