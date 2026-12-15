import 'dart:async';
import 'package:zerotier_one_flutter/features/tiles/quick_tiles_page.dart';
import 'package:prism_ui/prism_ui.dart' as prism;
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart'
    show
        SegmentedControl,
        SideSheet,
        SheetDragHandle,
        NavigationDock,
        NavigationBar,
        Slider,
        ColorStyle,
        ThemeMode,
        PopupAnchor,
        PopupMenu,
        AnchoredPopupRoute;
import 'package:zerotier_one_flutter/core/zerotier_engine.dart';
import 'package:zerotier_one_flutter/data/models.dart';
import 'package:zerotier_one_flutter/data/zerotier_store.dart';
import 'package:zerotier_one_flutter/features/settings/appearance_page.dart';
import 'package:zerotier_one_flutter/providers/app_providers.dart';
import 'package:zerotier_one_flutter/ui/style/ui_style_engine.dart';
import 'package:zerotier_one_flutter/ui/shell/desktop_shell.dart';

class _MemoryStore extends ZeroTierStore {
  _MemoryStore() : super(dataDir: Directory.systemTemp);

  PersistedState _state = const PersistedState();
  final _changes = StreamController<PersistedState>.broadcast();

  @override
  PersistedState get currentState => _state;

  @override
  Stream<PersistedState> get stream => _changes.stream;

  @override
  Future<PersistedState> updateState(
    PersistedState Function(PersistedState) transform,
  ) async {
    _state = transform(_state);
    _changes.add(_state);
    return _state;
  }

  @override
  Future<void> dispose() async {
    await _changes.close();
    await super.dispose();
  }
}

class _FakeEngine implements ZeroTierEngine {
  final _ctrl = StreamController<ZeroTierRuntimeSnapshot>.broadcast();
  final ZeroTierRuntimeSnapshot _snap = const ZeroTierRuntimeSnapshot(
    nodeIdHex: '1234567890',
    coreVersion: '1.12.2',
  );

  @override
  ZeroTierRuntimeSnapshot get currentSnapshot => _snap;

  @override
  Stream<ZeroTierRuntimeSnapshot> get runtimeStream => _ctrl.stream;

  @override
  Future<void> initialize() async {}
  @override
  Future<void> probeIdentity() async {}
  @override
  Future<void> connectNetwork(String networkIdHex) async {}
  @override
  Future<void> disconnect() async {}
  @override
  Future<void> reconfigureNetwork(String networkIdHex) async {}
  @override
  Future<void> orbitMoon(String worldIdHex, String seedHex) async {}
  @override
  Future<void> deorbitMoon(String worldIdHex) async {}
  @override
  Future<void> reloadPlanet() async {}
  @override
  Future<void> refreshPeers() async {}
  @override
  Future<void> resetIdentity() async {}
  @override
  Future<void> dispose() async => _ctrl.close();
}

void main() {
  testWidgets('Tile rename survives save and cancel transitions', (
    tester,
  ) async {
    final store = _MemoryStore();
    final engine = _FakeEngine();
    store._state = const PersistedState(
      tileSlots: [
        QuickTileSlot(
          slotIndex: 1,
          networkIdHex: '0123456789abcdef',
          customLabel: 'old',
        ),
      ],
    );

    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          zeroTierStoreProvider.overrideWithValue(store),
          zeroTierEngineProvider.overrideWithValue(engine),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final appearance = ref.watch(
              persistedStateProvider.select((s) => s.settings.appearance),
            );
            return UiStyleRegistry.resolve(appearance.uiStyle).buildAppRoot(
              appearance: appearance,
              systemDynamicSeed: null,
              locale: const Locale('zh'),
              navigatorKey: navKey,
              isDesktop: false,
              builder: (_, child) => child ?? const SizedBox.shrink(),
              home: const QuickTilesPage(),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    for (final save in [true, false]) {
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is prism.IconButton && w.tooltip == '编辑',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      await tester.enterText(
        find.byType(EditableText),
        save ? 'updated' : 'ignored',
      );
      await tester.pump();
      await tester.tap(find.text(save ? '保存' : '取消'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(store.currentState.tileSlots.single.customLabel, 'updated');
    }
  });

  test('System accent tracks changes while explicit colors stay fixed', () {
    final engine = UiStyleRegistry.availableStyles.first;
    Color primary(Color seed, int? color) => engine
        .resolveColorScheme(
          appearance: AppearanceSettings(primaryColor: color),
          brightness: Brightness.light,
          systemDynamicSeed: seed,
        )
        .primary;
    const red = Color(0xffdd1122);
    const blue = Color(0xff2255ee);
    expect(primary(red, null), isNot(primary(blue, null)));
    expect(primary(red, 0xff10893e), primary(blue, 0xff10893e));
  });

  testWidgets('Appearance groups and full-row taps use a compact menu anchor', (
    tester,
  ) async {
    expect(UiStyleRegistry.availableStyles.length, 1);
    expect(UiStyleRegistry.availableStyles.first.id, UiStyleId.materialYou);

    final store = _MemoryStore();
    final engine = _FakeEngine();

    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          zeroTierStoreProvider.overrideWithValue(store),
          zeroTierEngineProvider.overrideWithValue(engine),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final appearance = ref.watch(
              persistedStateProvider.select((s) => s.settings.appearance),
            );
            return UiStyleRegistry.resolve(appearance.uiStyle).buildAppRoot(
              appearance: appearance,
              systemDynamicSeed: null,
              locale: const Locale('zh'),
              navigatorKey: navKey,
              isDesktop: true,
              builder: (_, child) => child ?? const SizedBox.shrink(),
              home: const AppearancePage(isDesktopPlatform: true),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('外观'), findsWidgets);
    final auto = find.text('自动');
    final light = find.text('浅色');
    final dark = find.text('深色');
    expect(tester.getCenter(auto).dy, lessThan(tester.getCenter(light).dy));
    expect(tester.getCenter(light).dy, lessThan(tester.getCenter(dark).dy));
    expect(tester.getTopLeft(auto).dx, tester.getTopLeft(light).dx);
    expect(find.text('Material You'), findsOneWidget);
    final value = find.text('鲜艳');
    expect(value, findsOneWidget);
    final row = find.ancestor(of: value, matching: find.byType(PopupAnchor));
    final bounds = tester.getRect(row);
    final label = tester.getRect(value);
    for (final point in [
      bounds.centerLeft + const Offset(20, 0),
      label.center,
    ]) {
      await tester.tapAt(point);
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenu), findsOneWidget);
      final route =
          ModalRoute.of(tester.element(find.byType(PopupMenu)))!
              as AnchoredPopupRoute<void>;
      final anchor = route.anchorOf()!;
      expect(anchor.contains(label.center), isTrue);
      expect(anchor.width, lessThan(label.width + 45));
      expect(anchor.height, lessThan(bounds.height));
      if (point == label.center) {
        await tester.tap(find.text('柔和'));
      } else {
        navKey.currentState!.pop();
      }
      await tester.pumpAndSettle();
    }
    expect(store.currentState.settings.appearance.colorStyle, ColorStyle.soft);
    expect(find.text('柔和'), findsOneWidget);
    await tester.tap(light);
    await tester.pumpAndSettle();
    expect(store.currentState.settings.appearance.themeMode, ThemeMode.light);
    tester.view.physicalSize = const Size(320, 1800);
    await tester.pumpAndSettle();
    expect(find.text('液态玻璃'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Material You')).dy,
      lessThan(tester.getTopLeft(auto).dy),
    );
    await tester.tap(find.byKey(const ValueKey('add-color')));
    await tester.pumpAndSettle();
    expect(find.text('自定义颜色'), findsWidgets);
    expect(find.byType(SheetDragHandle), findsOneWidget);
    expect(tester.getTopLeft(find.byType(SheetDragHandle)).dy, greaterThan(0));
    expect(find.byType(SideSheet), findsNothing);
    expect(find.byType(GridView), findsOneWidget);
    await tester.tapAt(
      tester.getTopLeft(find.byType(GridView)) + const Offset(10, 10),
    );
    await tester.pumpAndSettle();
    final input = find.byType(EditableText);
    expect(tester.widget<EditableText>(input).controller.text, '#FFFFFF');
    final tabs = find.byType(SegmentedControl<int>);
    await tester.tap(tabs);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    await tester.tapAt(tester.getTopRight(tabs) + const Offset(-36, 20));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(3));
    await tester.enterText(input, '#10893E');
    await tester.pumpAndSettle();
    for (final text in ['色相', '饱和度', '亮度', '143°', '88%', '54%']) {
      expect(find.text(text), findsOneWidget);
    }
    await tester.tap(find.byType(Slider).last);
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsOneWidget);
    await tester.enterText(input, '#10893E');
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1150, 800);
    await tester.pumpAndSettle();
    expect(find.byType(SideSheet), findsOneWidget);
    expect(tester.widget<EditableText>(input).controller.text, '#10893E');
    expect(find.byType(Slider), findsNWidgets(3));
    await tester.tap(find.byKey(const ValueKey('save-color')));
    await tester.pumpAndSettle();
    expect(store.currentState.settings.appearance.primaryColor, 0xff10893e);
    tester.view.physicalSize = const Size(360, 1800);
    await tester.pumpAndSettle();
    expect(find.text('底栏'), findsOneWidget);
    expect(find.text('固定'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('系统强调色').first);
    await tester.pumpAndSettle();
    expect(store.currentState.settings.appearance.primaryColor, isNull);
    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(tester.getCenter(auto).dy, lessThan(tester.getCenter(light).dy));
    expect(tester.takeException(), isNull);
    navKey.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const DesktopHomeShell(),
      ),
    );
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationDock).hitTestable(), findsOneWidget);
    await store.updateAppearance(
      (a) => a.copyWith(floatingNavigationBar: false),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await engine.dispose();
    await store.dispose();
  });
}
