import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

class _PenCase {
  const _PenCase(
    this.method,
    this.invoke, {
    this.arguments,
    this.expectNullArguments = false,
    this.verify,
  });

  final String method;
  final Future<dynamic> Function(OnyxPenController controller) invoke;
  final Map<String, Object?>? arguments;
  final bool expectNullArguments;
  final void Function(Object? value)? verify;

  /// Test names may carry a suffix; the token before the space is the channel method.
  String get channelMethod => method.split(' ').first;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('onyx_device_plugin/pen_view_42');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  final responses = <String, Object?>{
    'getMaxTouchPressure': 1.5,
    'computeStrokePoints': <Object?>[
      <String, Object?>{
        'x': 1.0,
        'y': 2.0,
        'pressure': 0.5,
        'size': 0.1,
        'timestamp': 9,
      },
    ],
    'getPenState': <String, Object?>{
      'created': true,
      'inputEnabled': false,
      'renderEnabled': true,
    },
    'mapPoints': <String, Object?>{
      'points': <Object?>[10.0, 20.0],
    },
    'drawStrokeBitmap': true,
    'getCtpState': true,
    'filterStrokePoints': <String, Object?>{
      'points': <Object?>[
        <String, Object?>{
          'x': 1.0,
          'y': 2.0,
          'pressure': 0.5,
          'size': 0.1,
          'timestamp': 9,
        },
      ],
      'originalCount': 8,
      'filteredCount': 1,
    },
  };

  late OnyxPenController controller;

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return responses[call.method];
    });
    controller = OnyxPenController.createForTest(42);
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  const point = OnyxPenPoint(
    x: 1,
    y: 2,
    pressure: 0.5,
    size: 0.1,
    timestamp: 9,
  );

  final cases = <_PenCase>[
    _PenCase(
      'setInputEnabled',
      (c) => c.setInputEnabled(false),
      arguments: const {'enabled': false},
    ),
    _PenCase(
      'setManualTouchCapture',
      (c) => c.setManualTouchCapture(true),
      arguments: const {'enabled': true},
    ),
    _PenCase(
      'setRawRenderEnabled',
      (c) => c.setRawRenderEnabled(true),
      arguments: const {'enabled': true},
    ),
    _PenCase(
      'setFingerTouchEnabled',
      (c) => c.setFingerTouchEnabled(true),
      arguments: const {'enabled': true},
    ),
    _PenCase(
      'setFingerTouchState',
      (c) => c.setFingerTouchState(OnyxPenFingerState.pause),
      arguments: const {'state': 'PEN_PAUSE'},
    ),
    _PenCase(
      'setStyle',
      (c) => c.setStyle(OnyxPenStyle.squarePen),
      arguments: const {'style': 'SQUARE_PEN'},
    ),
    _PenCase(
      'setStrokeWidth',
      (c) => c.setStrokeWidth(4.5),
      arguments: const {'width': 4.5},
    ),
    _PenCase(
      'setColor',
      (c) => c.setColor(const Color(0xFF123456)),
      arguments: const {'color': 0xFF123456},
    ),
    _PenCase(
      'setPenUpRefresh',
      (c) => c.setPenUpRefresh(enabled: true, timeMs: 250),
      arguments: const {'enabled': true, 'timeMs': 250},
    ),
    _PenCase(
      'setDisableFingerTouchWhileWriting',
      (c) => c.setDisableFingerTouchWhileWriting(false),
      arguments: const {'enabled': false},
    ),
    _PenCase(
      'setAutoPauseEnabled',
      (c) => c.setAutoPauseEnabled(false),
      arguments: const {'enabled': false},
    ),
    _PenCase(
      'setRegionMode',
      (c) => c.setRegionMode(OnyxPenRegionMode.multi),
      arguments: const {'mode': 'MULTI'},
    ),
    _PenCase(
      'setMoveEraserEnabled',
      (c) => c.setMoveEraserEnabled(true),
      arguments: const {'enabled': true},
    ),
    _PenCase('clear', (c) => c.clear(), expectNullArguments: true),
    _PenCase(
      'getMaxTouchPressure',
      (c) => c.getMaxTouchPressure(),
      expectNullArguments: true,
      verify: (v) => expect(v, 1.5),
    ),
    _PenCase(
      'computeStrokePoints',
      (c) => c.computeStrokePoints(OnyxPenStyle.marker, const [point], 3),
      arguments: const {
        'style': 'MARKER',
        'width': 3.0,
        'points': <Object?>[
          <String, Object?>{
            'x': 1.0,
            'y': 2.0,
            'pressure': 0.5,
            'size': 0.1,
            'timestamp': 9,
          },
        ],
      },
      verify: (v) => expect((v! as List<OnyxPenPoint>).single.x, 1.0),
    ),
    _PenCase(
      'getPenState',
      (c) => c.getPenState(),
      expectNullArguments: true,
      verify: (v) => expect((v! as OnyxPenState).created, true),
    ),
    _PenCase(
      'configurePen',
      (c) => c.configurePen(const OnyxPenOptions(sideBtnErase: true)),
      arguments: const {
        'options': <String, Object?>{'sideBtnErase': true},
      },
    ),
    _PenCase(
      'setExcludeRects',
      (c) => c.setExcludeRects(const [OnyxRect(1, 2, 3, 4)]),
      arguments: const {
        'rects': <Object?>[
          <String, Object?>{
            'left': 1.0,
            'top': 2.0,
            'right': 3.0,
            'bottom': 4.0,
          },
        ],
      },
    ),
    _PenCase(
      'restartPenDrawing',
      (c) => c.restartPenDrawing(),
      expectNullArguments: true,
    ),
    _PenCase(
      'resetPenDefaults',
      (c) => c.resetPenDefaults(),
      expectNullArguments: true,
    ),
    _PenCase(
      'forceSetPenEnabled',
      (c) => c.forceSetPenEnabled(true),
      arguments: const {'enabled': true},
    ),
    _PenCase(
      'mapPoints',
      (c) => c.mapPoints(const [1, 2], mapping: OnyxPointMapping.toEpd),
      arguments: const {
        'points': <double>[1, 2],
        'mapping': 'TO_EPD',
      },
      verify: (v) => expect(v, <double>[10.0, 20.0]),
    ),
    _PenCase(
      'filterStrokePoints',
      (c) => c.filterStrokePoints(
        const [point],
        algorithm: OnyxStrokeFilterAlgorithm.uniform,
        tolerance: 0.5,
      ),
      arguments: const {
        'points': <Object?>[
          <String, Object?>{
            'x': 1.0,
            'y': 2.0,
            'pressure': 0.5,
            'size': 0.1,
            'timestamp': 9,
          },
        ],
        'algorithm': 'UNIFORM',
        'tolerance': 0.5,
      },
      verify: (v) => expect((v! as OnyxStrokeFilterResult).originalCount, 8),
    ),
    _PenCase(
      'filterStrokePoints omits tolerance',
      (c) => c.filterStrokePoints(const [point]),
      arguments: const {
        'points': <Object?>[
          <String, Object?>{
            'x': 1.0,
            'y': 2.0,
            'pressure': 0.5,
            'size': 0.1,
            'timestamp': 9,
          },
        ],
        'algorithm': 'RDP',
      },
    ),
    _PenCase(
      'resetStrokeFilterStats',
      (c) => c.resetStrokeFilterStats(),
      expectNullArguments: true,
    ),
    _PenCase(
      'dumpStrokeFilterStats',
      (c) => c.dumpStrokeFilterStats(),
      expectNullArguments: true,
    ),
    _PenCase(
      'setStrokeRegionConfig',
      (c) => c.setStrokeRegionConfig(const OnyxRect(0, 0, 100, 200), const [
        OnyxStrokeRegionConfig(strokeStyle: 1),
      ]),
      arguments: const {
        'rect': <String, Object?>{
          'left': 0.0,
          'top': 0.0,
          'right': 100.0,
          'bottom': 200.0,
        },
        'configs': <Object?>[
          <String, Object?>{
            'strokeStyle': 1,
            'strokeWidth': 3.0,
            'strokeColor': 0xFF000000,
            'eraserEnabled': false,
            'eraserPainter': 0,
            'penButton': '',
            'params': <double>[],
          },
        ],
      },
    ),
    _PenCase(
      'clearStrokeRegionConfig',
      (c) => c.clearStrokeRegionConfig(),
      expectNullArguments: true,
    ),
    _PenCase(
      'setWritingRegions',
      (c) => c.setWritingRegions(
        limitRects: const [OnyxRect(0, 0, 50, 100)],
        matrix: const [1, 0, 0, 0, 1, 0, 0, 0, 1],
      ),
      arguments: const {
        'limitRects': <Object?>[
          <String, Object?>{
            'left': 0.0,
            'top': 0.0,
            'right': 50.0,
            'bottom': 100.0,
          },
        ],
        'excludeRects': <Object?>[],
        'matrix': <double>[1, 0, 0, 0, 1, 0, 0, 0, 1],
      },
    ),
    _PenCase(
      'setWritingRegions defaults',
      (c) => c.setWritingRegions(),
      arguments: const {'limitRects': <Object?>[], 'excludeRects': <Object?>[]},
    ),
    _PenCase(
      'drawStrokeBitmap',
      (c) =>
          c.drawStrokeBitmap(Uint8List.fromList(const [1, 2, 3]), x: 5, y: 6),
      arguments: <String, Object?>{
        'bitmap': Uint8List.fromList(const [1, 2, 3]),
        'x': 5,
        'y': 6,
      },
      verify: (v) => expect(v, true),
    ),
    _PenCase(
      'startManagedPenDrawing',
      (c) => c.startManagedPenDrawing(
        style: OnyxPenStyle.fountain,
        updateMode: 'DU',
      ),
      arguments: const {'style': 'FOUNTAIN', 'updateMode': 'DU'},
    ),
    _PenCase(
      'startManagedPenDrawing defaults',
      (c) => c.startManagedPenDrawing(),
      arguments: const <String, Object?>{},
    ),
    _PenCase(
      'feedManagedPenPoint',
      (c) => c.feedManagedPenPoint(3, 4, phase: OnyxManagedPenPhase.move),
      arguments: const {'x': 3.0, 'y': 4.0, 'phase': 'MOVE'},
    ),
    _PenCase(
      'stopManagedPenDrawing',
      (c) => c.stopManagedPenDrawing(),
      expectNullArguments: true,
    ),
    _PenCase(
      'beginManualStroke',
      (c) => c.beginManualStroke(style: OnyxPenStyle.dash, width: 5),
      arguments: const {'style': 'DASH', 'width': 5.0},
    ),
    _PenCase(
      'beginManualStroke defaults',
      (c) => c.beginManualStroke(),
      arguments: const <String, Object?>{},
    ),
    _PenCase(
      'feedManualPoint',
      (c) => c.feedManualPoint(1, 2, pressure: 0.3, size: 0.4, timestamp: 123),
      arguments: const {
        'point': <String, Object?>{
          'x': 1.0,
          'y': 2.0,
          'pressure': 0.3,
          'size': 0.4,
          'timestamp': 123,
        },
      },
    ),
    _PenCase(
      'feedManualPoints',
      (c) => c.feedManualPoints(const [point]),
      arguments: const {
        'points': <Object?>[
          <String, Object?>{
            'x': 1.0,
            'y': 2.0,
            'pressure': 0.5,
            'size': 0.1,
            'timestamp': 9,
          },
        ],
      },
    ),
    _PenCase(
      'finishManualStroke',
      (c) => c.finishManualStroke(3, 4, timestamp: 456),
      arguments: const {
        'point': <String, Object?>{
          'x': 3.0,
          'y': 4.0,
          'pressure': 0.0,
          'size': 0.0,
          'timestamp': 456,
        },
      },
    ),
    _PenCase(
      'pauseManagedPenDrawing',
      (c) => c.pauseManagedPenDrawing(),
      expectNullArguments: true,
    ),
    _PenCase(
      'resumeManagedPenDrawing',
      (c) => c.resumeManagedPenDrawing(),
      expectNullArguments: true,
    ),
    _PenCase(
      'appendManagedCurvePoint',
      (c) => c.appendManagedCurvePoint(1, 2, mode: OnyxUpdateMode.gc),
      arguments: const {'x': 1.0, 'y': 2.0, 'mode': 'GC'},
    ),
    _PenCase(
      'setOverlayMode',
      (c) => c.setOverlayMode(true),
      arguments: const {'enabled': true},
    ),
    _PenCase('getCtpState', (c) => c.getCtpState(), expectNullArguments: true),
    _PenCase(
      'configurePen advanced options',
      (c) => c.configurePen(
        const OnyxPenOptions(
          hostViewScrollListenerEnabled: true,
          penDebugEnabled: true,
        ),
      ),
      arguments: const {
        'options': <String, Object?>{
          'hostViewScrollListenerEnabled': true,
          'penDebugEnabled': true,
        },
      },
    ),
  ];

  group('pen_view channel contract (${cases.length} calls)', () {
    for (final c in cases) {
      test(c.method, () async {
        final value = await c.invoke(controller);
        expect(calls, hasLength(1), reason: c.method);
        expect(calls.single.method, c.channelMethod);
        if (c.arguments != null) {
          expect(calls.single.arguments, c.arguments, reason: c.method);
        } else if (c.expectNullArguments) {
          expect(calls.single.arguments, isNull, reason: c.method);
        }
        c.verify?.call(value);
      });
    }
  });

  group('pen controller edge cases', () {
    test('computeStrokePoints short-circuits on empty input', () async {
      final result = await controller.computeStrokePoints(
        OnyxPenStyle.marker,
        const <OnyxPenPoint>[],
        3,
      );
      expect(result, isEmpty);
      expect(calls, isEmpty);
    });

    test('feedManualPoints skips empty batches', () async {
      await controller.feedManualPoints(const <OnyxPenPoint>[]);
      expect(calls, isEmpty);
    });

    test('null numeric result falls back to zero', () async {
      responses['getMaxTouchPressure'] = null;
      expect(await controller.getMaxTouchPressure(), 0);
      responses['getMaxTouchPressure'] = 1.5;
    });

    test('null boolean result falls back to false', () async {
      responses['drawStrokeBitmap'] = null;
      expect(await controller.drawStrokeBitmap(Uint8List(0)), false);
      responses['drawStrokeBitmap'] = true;
    });

    test('argument validation', () {
      expect(() => controller.setStrokeWidth(0), throwsArgumentError);
      expect(
        () => controller.setPenUpRefresh(enabled: true, timeMs: -1),
        throwsArgumentError,
      );
    });

    test('getCtpState falls back when the platform returns null', () async {
      responses['getCtpState'] = null;
      expect(await controller.getCtpState(), false);
      responses['getCtpState'] = true;
    });

    test('setOverlayMode forwards both states', () async {
      await controller.setOverlayMode(false);
      expect(calls.single.method, 'setOverlayMode');
      expect(calls.single.arguments, <String, Object?>{'enabled': false});
    });

    test('getCtpState returns the platform value', () async {
      expect(await controller.getCtpState(), true);
    });
  });

  group('native → dart callbacks', () {
    test('stroke callback parses an eraser stroke', () async {
      OnyxPenStroke? received;
      final withCallback = OnyxPenController.createForTest(
        42,
        onStroke: (stroke) => received = stroke,
      );
      await withCallback.handleCallForTest(
        const MethodCall('stroke', {
          'isEraser': true,
          'points': <Object?>[
            <String, Object?>{
              'x': 7.0,
              'y': 8.0,
              'pressure': 1.0,
              'size': 0.5,
              'timestamp': 12,
            },
          ],
        }),
      );
      expect(received, isNotNull);
      expect(received!.isEraser, true);
      expect(received!.points.single.x, 7.0);
    });

    test('penActive callback parses the active point', () async {
      OnyxPenPoint? received;
      final withCallback = OnyxPenController.createForTest(
        42,
        onPenActive: (point) => received = point,
      );
      await withCallback.handleCallForTest(
        const MethodCall('penActive', {
          'x': 3.0,
          'y': 4.0,
          'pressure': 0.2,
          'size': 0.1,
          'timestamp': 5,
        }),
      );
      expect(received, isNotNull);
      expect(received!.y, 4.0);
      expect(received!.timestamp, 5);
    });

    test('penEvent drives live point count and writing state', () async {
      final events = <OnyxPenEvent>[];
      final withCallback = OnyxPenController.createForTest(
        45,
        onEvent: events.add,
      );
      for (final payload in <Map<String, Object?>>[
        <String, Object?>{'type': 'started', 'points': 0},
        <String, Object?>{'type': 'progress', 'points': 42},
        <String, Object?>{'type': 'finished', 'points': 0},
      ]) {
        await withCallback.handleCallForTest(MethodCall('penEvent', payload));
      }
      expect(events.map((event) => event.type), <OnyxPenEventType>[
        OnyxPenEventType.started,
        OnyxPenEventType.progress,
        OnyxPenEventType.finished,
      ]);
      expect(events[1].points, 42);
    });

    test('malformed callback payload is reported back to native', () async {
      // Parse failures must be rethrown so native receives a channel error.
      final withCallback = OnyxPenController.createForTest(44);
      await expectLater(
        withCallback.handleCallForTest(const MethodCall('stroke', 'not-a-map')),
        throwsStateError,
      );
    });

    test('malformed penEvent payload is reported back to native', () async {
      final withCallback = OnyxPenController.createForTest(44);
      await expectLater(
        withCallback.handleCallForTest(
          const MethodCall('penEvent', <String, Object?>{
            'type': 'progress',
            'points': 'bad',
          }),
        ),
        throwsA(isA<TypeError>()),
      );
    });

    test('callbacks without listeners are ignored', () async {
      final withCallback = OnyxPenController.createForTest(44);
      await withCallback.handleCallForTest(
        const MethodCall('stroke', <String, Object?>{
          'isEraser': false,
          'points': <Object?>[],
        }),
      );
      await withCallback.handleCallForTest(const MethodCall('penActive', null));
    });

    test('unknown callback and null penActive payload are ignored', () async {
      var strokeCount = 0;
      var activeCount = 0;
      final withCallback = OnyxPenController.createForTest(
        42,
        onStroke: (_) => strokeCount++,
        onPenActive: (_) => activeCount++,
      );
      await withCallback.handleCallForTest(
        const MethodCall('unexpected', null),
      );
      await withCallback.handleCallForTest(const MethodCall('penActive', null));
      expect(strokeCount, 0);
      expect(activeCount, 0);
    });
  });
}
