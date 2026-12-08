// NoteX2 end-to-end handwriting flow test.
//
// Unlike platform_view_integration_test.dart, this follows one writing session:
// PlatformView creation -> TouchHelper state -> manual stroke API ->
// native stroke callbacks -> point processing -> style/width/region settings ->
// clear -> full refresh. Visual confirmation is done on the device screen.
//
// Kernel events from the stylus cannot be injected via adb (SELinux blocks /dev/input/event3).
// stroke / penActive are injected through test hooks. All logs use the [PEN] prefix.

// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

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

const _touchPoint = <String, Object?>{
  'x': 300.0,
  'y': 400.0,
  'pressure': 0.6,
  'size': 1.0,
  'timestamp': 1234,
};

/// A diagonal stroke in SurfaceView physical pixels (NoteX2: 1404x1872).
List<OnyxPenPoint> _strokePoints() => List<OnyxPenPoint>.generate(
  24,
  (index) => OnyxPenPoint(
    x: 220.0 + index * 24,
    y: 340.0 + index * 12,
    pressure: 0.6,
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

Future<void> _tapAndWait(
  WidgetTester tester,
  Finder finder,
  DemoResultNotifier results,
  String messagePart,
) async {
  await tester.tap(finder);
  await _pumpUntil(
    tester,
    () => results.value?.message.contains(messagePart) ?? false,
    reason:
        '点击 $finder 后结果栏应出现「$messagePart」，实际：'
        '${results.value?.message}',
  );
  expect(results.value?.isError, isFalse);
  debugPrint('[PEN] ${results.value!.message}');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('NoteX2 手写画板完整流程', (tester) async {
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
    debugPrint('[PEN] OnyxPenView created');

    // 1. Wait for the native surface and TouchHelper.
    OnyxPenState? state;
    for (var i = 0; i < 40; i++) {
      state = await controller.getPenState();
      if (state.created) break;
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(state?.created, isTrue, reason: 'TouchHelper 未创建');
    final pressure = await controller.getMaxTouchPressure();
    expect(pressure, greaterThan(0));
    debugPrint(
      '[PEN] state created=${state!.created} input=${state.inputEnabled} '
      'render=${state.renderEnabled} maxPressure=$pressure',
    );

    // 2. Style, width, color and input toggles reach native.
    await controller.setStyle(OnyxPenStyle.fountain);
    await controller.setStrokeWidth(5);
    await controller.setColor(const Color(0xFF000000));
    await controller.setInputEnabled(true);
    await controller.setFingerTouchEnabled(false);

    // 3. Switch to the SDK App renderer and verify manual stroke APIs.
    await controller.setManualTouchCapture(true);
    await controller.setInputEnabled(true);
    await controller.beginManualStroke(style: OnyxPenStyle.fountain, width: 5);
    final points = _strokePoints();
    await controller.feedManualPoints(points);
    await controller.finishManualStroke(points.last.x, points.last.y);
    debugPrint('[PEN] manual stroke drawn points=${points.length}');

    // 4. Native stroke callbacks drive point stats and UI hints.
    await controller.handleCallForTest(
      MethodCall('stroke', <String, Object?>{
        'isEraser': false,
        'points': points.map((point) => point.toMap()).toList(growable: false),
      }),
    );
    await controller.handleCallForTest(
      const MethodCall('penActive', _touchPoint),
    );
    await tester.pump();
    expect(
      find.textContaining('1 笔 / ${points.length} 点'),
      findsOneWidget,
      reason: 'stroke 回调应更新工具栏统计',
    );
    expect(find.textContaining('请用触控笔在此区域书写'), findsNothing);
    expect(find.textContaining('笔激活 1 次'), findsOneWidget);
    debugPrint('[PEN] stroke + penActive callbacks reflected in UI');

    // 5. SDK point computation and RDP filtering.
    final computed = await controller.computeStrokePoints(
      OnyxPenStyle.fountain,
      points,
      5,
    );
    expect(computed, isNotEmpty);
    final filtered = await controller.filterStrokePoints(points);
    expect(filtered.originalCount, points.length);
    expect(filtered.filteredCount, greaterThan(0));
    debugPrint(
      '[PEN] compute=${computed.length} rdp '
      '${filtered.originalCount}->${filtered.filteredCount}',
    );

    // 6. AppBar and toolbar actions report to the persistent result bar.
    await _tapAndWait(
      tester,
      find.byIcon(Icons.calculate_outlined),
      results,
      '个点',
    );
    await _tapAndWait(tester, find.byIcon(Icons.timeline), results, 'RDP 滤波');
    await _tapAndWait(tester, find.byIcon(Icons.grid_on), results, '书写区');
    await _tapAndWait(tester, find.byIcon(Icons.info_outline), results, '已创建');
    await _tapAndWait(
      tester,
      find.byIcon(Icons.touch_app_outlined),
      results,
      '手指书写状态',
    );
    await _tapAndWait(tester, find.byIcon(Icons.refresh), results, '全屏刷新');

    // 7. Width slider commits to native only on release.
    await tester.drag(find.byType(Slider).first, const Offset(120, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
    debugPrint('[PEN] stroke width slider drag ok');

    // 8. Writing settings sheet updates only local toggles.
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pump();
    expect(find.text('书写设置'), findsOneWidget);
    expect(find.byType(EinkSwitchTile), findsNWidgets(6));
    final rawRenderTile = find.ancestor(
      of: find.text('系统直接渲染'),
      matching: find.byType(EinkSwitchTile),
    );
    final rawRenderSwitch = find.descendant(
      of: rawRenderTile,
      matching: find.byType(EinkSwitch),
    );
    await tester.tap(rawRenderSwitch);
    await tester.pump();
    expect(
      find.descendant(of: rawRenderSwitch, matching: find.text('关')),
      findsOneWidget,
    );
    final renderState = await controller.getPenState();
    debugPrint(
      '[PEN] rawRender off -> renderEnabled=${renderState.renderEnabled}',
    );
    // Restore system raw drawing for later tests.
    await tester.tap(rawRenderSwitch);
    await tester.pump();
    Navigator.of(tester.element(find.text('书写设置'))).pop();
    await tester.pump();
    expect(find.text('书写设置'), findsNothing);
    debugPrint('[PEN] settings sheet ok');

    // 9. Manual-pipeline UI toggle: switch renderer on, then back.
    await _tapAndWait(tester, find.byIcon(Icons.edit_note), results, '手动管线');
    expect(
      (await controller.getPenState()).inputEnabled,
      isTrue,
      reason: 'App 渲染器需要从原生 onTouch 取点，输入必须保持开启',
    );
    // Ink is always drawn by native SDK; no Flutter ink painter is allowed.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter.runtimeType.toString().contains('InkPainter'),
      ),
      findsNothing,
    );
    await tester.tap(find.byIcon(Icons.gesture));
    await _pumpUntil(
      tester,
      () => results.value?.message.contains('TouchHelper') ?? false,
      reason: '切回 TouchHelper',
    );
    expect((await controller.getPenState()).inputEnabled, isTrue);
    debugPrint('[PEN] pipeline toggle ok');

    // 10. Clear resets ink, stats and hints.
    await _tapAndWait(
      tester,
      find.byIcon(Icons.delete_outline),
      results,
      '已清屏',
    );
    expect(find.textContaining('0 笔 / 0 点'), findsOneWidget);
    expect(find.textContaining('请用触控笔在此区域书写'), findsOneWidget);
    debugPrint('[PEN] clear resets counters and hint');

    // Cleanup: restore input and system raw drawing for manual verification.
    await controller.setManualTouchCapture(false);
    await controller.setInputEnabled(true);
    await controller.setRawRenderEnabled(true);
    debugPrint('[PEN] handwriting flow PASSED');
  });
}
