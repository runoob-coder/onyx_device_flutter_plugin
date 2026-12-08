// Device coverage for all 8 pen styles (ink drawn by native Onyx SDK view).
//
// Dart only issues commands and checks callbacks: after switching to the App renderer,
// it sets each style and width, injects stroke callbacks and checks point stats.
// Visual rendering (setStrokeStyle, ink differences, clear) needs manual confirmation on device.

// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';
import 'package:onyx_device_plugin_example/eink_theme.dart';
import 'package:onyx_device_plugin_example/l10n/app_delegates.dart';
import 'package:onyx_device_plugin_example/l10n/app_localizations.dart';
import 'package:onyx_device_plugin_example/pages/pen_page.dart';
import 'package:onyx_device_plugin_example/widgets/common.dart';

/// A curved stroke using SDK coordinate semantics (SurfaceView physical pixels).
List<OnyxPenPoint> _trajectory() => List<OnyxPenPoint>.generate(
  24,
  (index) => OnyxPenPoint(
    x: 200 + index * 26.0,
    y: 420 + 90 * math.sin(index / 3),
    pressure: 0.5 + 0.5 * math.sin(math.pi * index / 23),
    size: 1,
    timestamp: 1000 + index * 16,
  ),
  growable: false,
);

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps && !condition(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(condition(), isTrue, reason: '等待超时：$reason');
}

bool _hasFlutterInkPainter() => find
    .byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          widget.painter != null &&
          widget.painter.runtimeType.toString().contains('InkPainter'),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('8 种笔型的完整手写链路（原生 SDK 渲染）', (tester) async {
    final ready = Completer<OnyxPenController>();
    final results = DemoResultNotifier(null);
    addTearDown(results.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildEinkTheme(Brightness.light),
        locale: const Locale('zh'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: DemoResultScope(
          notifier: results,
          child: PenPage(onViewCreated: ready.complete),
        ),
      ),
    );
    await _pumpUntil(
      tester,
      () => ready.isCompleted,
      reason: 'OnyxPenView PlatformView 创建',
    );
    final controller = await ready.future;
    debugPrint('[STYLE] OnyxPenView created');

    // Switch to the SDK App touch renderer: SDK reads points from onTouch.
    await tester.tap(find.byIcon(Icons.edit_note));
    await tester.pump();
    await _pumpUntil(
      tester,
      () => results.value?.message.contains('手动管线') ?? false,
      reason: '切换到 SDK App 渲染器',
    );
    expect(
      (await controller.getPenState()).inputEnabled,
      isTrue,
      reason: 'App 渲染器需要输入开启',
    );
    expect(_hasFlutterInkPainter(), isFalse, reason: '笔迹不得由 Flutter 自绘');
    debugPrint('[STYLE] SDK App touch render active');

    final points = _trajectory();

    for (var index = 0; index < OnyxPenStyle.values.length; index++) {
      final style = OnyxPenStyle.values[index];
      final width = 2.0 + index;

      // Change style through UI, triggering controller.setStyle -> SDK setStrokeStyle.
      await tester.tap(find.text(style.name));
      await tester.pump();
      await controller.setStrokeWidth(width);
      final state = await controller.getPenState();
      expect(state.created, isTrue, reason: '${style.name} TouchHelper 状态');
      expect(state.inputEnabled, isTrue);

      // Stroke reported on pen-up: Dart only records stats, never draws ink.
      await controller.handleCallForTest(
        const MethodCall('penActive', <String, Object?>{
          'x': 200.0,
          'y': 420.0,
          'pressure': 0.6,
          'size': 1.0,
          'timestamp': 1000,
        }),
      );
      await controller.handleCallForTest(
        MethodCall('stroke', <String, Object?>{
          'isEraser': false,
          'points': points
              .map((point) => point.toMap())
              .toList(growable: false),
        }),
      );
      await tester.pump();

      expect(
        find.textContaining(
          '${index + 1} 笔 / ${(index + 1) * points.length} 点',
        ),
        findsOneWidget,
        reason: '${style.name} 的 stroke 回调应累计到工具栏',
      );
      expect(_hasFlutterInkPainter(), isFalse);

      final computed = await controller.computeStrokePoints(
        style,
        points,
        width,
      );
      expect(computed, isNotEmpty, reason: '${style.name} 点列计算');
      final filtered = await controller.filterStrokePoints(points);
      expect(filtered.originalCount, points.length);
      expect(filtered.filteredCount, greaterThan(0));
      debugPrint(
        '[STYLE] ${style.name} width=$width computed=${computed.length} '
        'rdp=${filtered.originalCount}->${filtered.filteredCount}',
      );
    }

    // Clear resets stats; native clearSurface removes the ink.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await _pumpUntil(
      tester,
      () => results.value?.message.contains('已清屏') ?? false,
      reason: '清屏',
    );
    expect(find.textContaining('0 笔 / 0 点'), findsOneWidget);

    // Cleanup: restore the default renderer and input.
    await controller.setRawRenderEnabled(true);
    await controller.setManualTouchCapture(false);
    await controller.setInputEnabled(true);
    debugPrint('[STYLE] all ${OnyxPenStyle.values.length} styles PASSED');
  });
}
