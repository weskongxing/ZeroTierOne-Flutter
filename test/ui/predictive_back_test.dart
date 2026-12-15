import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart'
    show BannerHost, CardPageRoute, PrismApp;
import 'package:zerotier_one_flutter/data/models.dart';
import 'package:zerotier_one_flutter/platform/desktop/windows_title_bar.dart';
import 'package:zerotier_one_flutter/ui/style/ui_style_engine.dart';

Widget root(GlobalKey<NavigatorState> key, bool enabled) =>
    UiStyleRegistry.availableStyles.first.buildAppRoot(
      appearance: AppearanceSettings(predictiveBack: enabled),
      systemDynamicSeed: null,
      locale: const Locale('zh'),
      navigatorKey: key,
      isDesktop: defaultTargetPlatform == TargetPlatform.windows,
      builder: (_, child) => child!,
      home: const Text('root'),
    );

void main() {
  test('Predictive back defaults on and persists an opt out', () {
    final old = AppearanceSettings.fromJson({});
    expect(old.predictiveBack, isTrue);
    final saved = old.copyWith(predictiveBack: false);
    expect(AppearanceSettings.fromJson(saved.toJson()).predictiveBack, isFalse);
  });

  testWidgets('Windows banners clear the title bar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await tester.pumpWidget(root(GlobalKey<NavigatorState>(), true));
      final app = tester.widget<PrismApp>(find.byType(PrismApp));
      expect(app.bannerTopInset, WindowsTitleBar.barHeight + 8);
      expect(app.predictiveBack, isFalse);
      await tester.pumpAndSettle();
      BannerHost.maybeOf(
        tester.element(find.text('root')),
      )!.show('已复制 Node ID');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      final notification = find.ancestor(
        of: find.text('已复制 Node ID'),
        matching: find.byWidgetPredicate(
          (w) => w is Positioned && w.top == WindowsTitleBar.barHeight + 8,
        ),
      );
      expect(notification, findsOneWidget);
      expect(tester.getTopLeft(notification).dy, WindowsTitleBar.barHeight + 8);
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets(
    'Android predictive back follows, cancels, honors opt out and commits',
    (tester) async {
      final key = GlobalKey<NavigatorState>();
      Future<void> gesture(String method, [double progress = 0]) async {
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          SystemChannels.backGesture.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, {
              'touchOffset': [5.0, 300.0],
              'progress': progress,
              'swipeEdge': 0,
            }),
          ),
          (_) {},
        );
        await tester.pump();
      }

      await tester.pumpWidget(root(key, true));
      await tester.pumpAndSettle();
      final route = CardPageRoute<void>(builder: (_) => const Text('detail'));
      key.currentState!.push(route);
      await tester.pumpAndSettle();
      await gesture('startBackGesture');
      await gesture('updateBackGestureProgress', .4);
      expect(route.animation!.value, closeTo(.6, .001));
      await gesture('cancelBackGesture');
      await tester.pumpAndSettle();
      expect(route.animation!.value, 1);
      expect(route.isCurrent, isTrue);
      await tester.pumpWidget(root(key, false));
      await gesture('startBackGesture');
      await gesture('updateBackGestureProgress', .4);
      expect(route.animation!.value, 1);
      await gesture('cancelBackGesture');
      await tester.pumpWidget(root(key, true));
      await gesture('startBackGesture');
      await gesture('updateBackGestureProgress', .65);
      await gesture('commitBackGesture');
      await tester.pumpAndSettle();
      expect(key.currentState!.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}
