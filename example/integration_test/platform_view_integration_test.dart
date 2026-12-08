// Device integration test: both PlatformViews must be created and accept all commands.
// Unsupported features may return a structured error.
//
// Stroke callbacks require real pen input or page JavaScript to fire.
// Automated cases only verify registration; see README for manual verification.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

Future<void> _call(String label, Future<void> Function() action) async {
  try {
    await action();
  } on PlatformException catch (error) {
    debugPrint('[$label] structured error: ${error.code} ${error.message}');
    expect(error.code, isNotEmpty);
  }
}

Future<T> _waitForController<T>(WidgetTester tester, Completer<T> ready) async {
  for (var i = 0; i < 100 && !ready.isCompleted; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(
    ready.isCompleted,
    true,
    reason: 'PlatformView 未在 10 秒内创建，请确认运行于 Android 真机',
  );
  return ready.future;
}

const _points = <OnyxPenPoint>[
  OnyxPenPoint(x: 10, y: 20, pressure: 0.5, size: 1, timestamp: 1),
  OnyxPenPoint(x: 12, y: 24, pressure: 0.6, size: 1, timestamp: 2),
  OnyxPenPoint(x: 16, y: 30, pressure: 0.7, size: 1, timestamp: 3),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('OnyxPenView creates and accepts every controller command', (
    tester,
  ) async {
    final ready = Completer<OnyxPenController>();
    final strokes = <OnyxPenStroke>[];
    final activePoints = <OnyxPenPoint>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 600,
            child: OnyxPenView(
              onViewCreated: ready.complete,
              onStroke: strokes.add,
              onPenActive: activePoints.add,
            ),
          ),
        ),
      ),
    );
    final controller = await _waitForController(tester, ready);
    expect(strokes, isEmpty);
    expect(activePoints, isEmpty);

    // Basic toggles
    await _call('setInputEnabled', () => controller.setInputEnabled(true));
    await _call(
      'setRawRenderEnabled',
      () => controller.setRawRenderEnabled(true),
    );
    await _call(
      'setFingerTouchEnabled',
      () => controller.setFingerTouchEnabled(false),
    );
    await _call(
      'setFingerTouchState',
      () => controller.setFingerTouchState(OnyxPenFingerState.drawing),
    );
    await _call('setStyle', () => controller.setStyle(OnyxPenStyle.dash));
    await _call('setStrokeWidth', () => controller.setStrokeWidth(4));
    await _call('setColor', () => controller.setColor(const Color(0xFF000000)));
    await _call(
      'setPenUpRefresh',
      () => controller.setPenUpRefresh(enabled: false),
    );
    await _call(
      'setDisableFingerTouchWhileWriting',
      () => controller.setDisableFingerTouchWhileWriting(true),
    );
    await _call(
      'setAutoPauseEnabled',
      () => controller.setAutoPauseEnabled(true),
    );
    await _call(
      'setRegionMode',
      () => controller.setRegionMode(OnyxPenRegionMode.single),
    );
    await _call(
      'setMoveEraserEnabled',
      () => controller.setMoveEraserEnabled(false),
    );
    // State queries and point processing
    await _call('getMaxTouchPressure', () async {
      expect(await controller.getMaxTouchPressure(), isA<double>());
    });
    await _call('getPenState', () async {
      expect(await controller.getPenState(), isA<OnyxPenState>());
    });
    await _call('computeStrokePoints', () async {
      final result = await controller.computeStrokePoints(
        OnyxPenStyle.marker,
        _points,
        3,
      );
      expect(result, isA<List<OnyxPenPoint>>());
    });
    await _call('filterStrokePoints', () async {
      final result = await controller.filterStrokePoints(_points);
      expect(result.originalCount, _points.length);
    });
    await _call(
      'resetStrokeFilterStats',
      () => controller.resetStrokeFilterStats(),
    );
    await _call(
      'dumpStrokeFilterStats',
      () => controller.dumpStrokeFilterStats(),
    );
    await _call('mapPoints', () async {
      expect(await controller.mapPoints(const [10, 20]), hasLength(2));
    });

    // Region configuration
    await _call(
      'setStrokeRegionConfig',
      () => controller.setStrokeRegionConfig(
        const OnyxRect(0, 0, 400, 600),
        const [OnyxStrokeRegionConfig(strokeStyle: 1, strokeWidth: 4)],
      ),
    );
    await _call(
      'clearStrokeRegionConfig',
      () => controller.clearStrokeRegionConfig(),
    );
    await _call(
      'setWritingRegions',
      () => controller.setWritingRegions(
        limitRects: const [OnyxRect(0, 0, 400, 600)],
      ),
    );
    await _call(
      'setWritingRegions(default)',
      () => controller.setWritingRegions(),
    );
    await _call(
      'setExcludeRects',
      () => controller.setExcludeRects(const [OnyxRect(180, 280, 220, 320)]),
    );
    await _call(
      'setExcludeRects(empty)',
      () => controller.setExcludeRects(const []),
    );

    // TouchHelper switches and state machine
    await _call(
      'configurePen',
      () => controller.configurePen(
        const OnyxPenOptions(
          sideBtnErase: true,
          filterRepeatMovePoint: true,
          hostViewScrollListenerEnabled: true,
          penDebugEnabled: false,
        ),
      ),
    );
    await _call('setOverlayMode', () => controller.setOverlayMode(true));
    await _call(
      'setOverlayMode(restore)',
      () => controller.setOverlayMode(false),
    );
    await _call('getCtpState', () async {
      await controller.getCtpState();
    });
    await _call('restartPenDrawing', () => controller.restartPenDrawing());
    await _call('resetPenDefaults', () => controller.resetPenDefaults());
    await _call(
      'forceSetPenEnabled',
      () => controller.forceSetPenEnabled(true),
    );

    // Bitmap drawing: invalid bytes must return a structured error
    await _call('drawStrokeBitmap', () async {
      await controller.drawStrokeBitmap(Uint8List.fromList(const [0, 1, 2]));
    });

    // EpdPenManager pipeline (exclusive with TouchHelper; restore afterwards)
    await _call(
      'setInputEnabled(false)',
      () => controller.setInputEnabled(false),
    );
    await _call(
      'startManagedPenDrawing',
      () => controller.startManagedPenDrawing(style: OnyxPenStyle.fountain),
    );
    await _call(
      'feedManagedPenPoint(down)',
      () => controller.feedManagedPenPoint(
        10,
        20,
        phase: OnyxManagedPenPhase.down,
      ),
    );
    await _call(
      'feedManagedPenPoint(move)',
      () => controller.feedManagedPenPoint(
        12,
        24,
        phase: OnyxManagedPenPhase.move,
      ),
    );
    await _call(
      'feedManagedPenPoint(up)',
      () =>
          controller.feedManagedPenPoint(12, 24, phase: OnyxManagedPenPhase.up),
    );
    await _call(
      'pauseManagedPenDrawing',
      () => controller.pauseManagedPenDrawing(),
    );
    await _call(
      'resumeManagedPenDrawing',
      () => controller.resumeManagedPenDrawing(),
    );
    await _call(
      'appendManagedCurvePoint',
      () => controller.appendManagedCurvePoint(20, 30, mode: OnyxUpdateMode.du),
    );
    await _call(
      'stopManagedPenDrawing',
      () => controller.stopManagedPenDrawing(),
    );
    await _call(
      'setInputEnabled(true)',
      () => controller.setInputEnabled(true),
    );

    // Manual stroke pipeline
    await _call(
      'beginManualStroke',
      () => controller.beginManualStroke(style: OnyxPenStyle.fountain),
    );
    await _call('feedManualPoint', () => controller.feedManualPoint(10, 20));
    await _call(
      'finishManualStroke',
      () => controller.finishManualStroke(12, 24),
    );

    await _call('clear', () => controller.clear());
  });

  testWidgets('OnyxWebView creates and accepts every controller command', (
    tester,
  ) async {
    final ready = Completer<OnyxWebViewController>();
    var penExitCount = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 600,
            child: OnyxWebView(
              initialUrl: '',
              javaScriptEnabled: true,
              onViewCreated: ready.complete,
              onPenExitRequested: () => penExitCount++,
            ),
          ),
        ),
      ),
    );
    final controller = await _waitForController(tester, ready);
    expect(penExitCount, 0);

    await _call('loadUrl', () => controller.loadUrl('about:blank'));
    await _call('reload', () => controller.reload());
    await _call('canGoBack', () async {
      expect(await controller.canGoBack(), isA<bool>());
    });
    await _call('goBack', () => controller.goBack());
    await _call(
      'setContrastOptimize',
      () => controller.setContrastOptimize(false),
    );
    await _call('setPenEnabled', () => controller.setPenEnabled(true));
    await _call('setPenStyle', () => controller.setPenStyle(OnyxPenStyle.dash));
    await _call('setPenWidth', () => controller.setPenWidth(4));
    await _call('clearPen', () => controller.clearPen());
    await _call('setPenEnabled(false)', () => controller.setPenEnabled(false));
  });
}
