import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

class _WebCase {
  const _WebCase(
    this.method,
    this.invoke, {
    this.arguments,
    this.expectNullArguments = false,
    this.verify,
  });

  final String method;
  final Future<dynamic> Function(OnyxWebViewController controller) invoke;
  final Map<String, Object?>? arguments;
  final bool expectNullArguments;
  final void Function(Object? value)? verify;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('onyx_device_plugin/web_view_7');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  final responses = <String, Object?>{'canGoBack': true};
  late OnyxWebViewController controller;

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return responses[call.method];
    });
    controller = OnyxWebViewController.createForTest(7);
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  final cases = <_WebCase>[
    _WebCase(
      'loadUrl',
      (c) => c.loadUrl('https://flutter.dev'),
      arguments: const {'url': 'https://flutter.dev'},
    ),
    _WebCase('reload', (c) => c.reload(), expectNullArguments: true),
    _WebCase(
      'canGoBack',
      (c) => c.canGoBack(),
      expectNullArguments: true,
      verify: (v) => expect(v, true),
    ),
    _WebCase('goBack', (c) => c.goBack(), expectNullArguments: true),
    _WebCase(
      'setContrastOptimize',
      (c) => c.setContrastOptimize(false),
      arguments: const {'enabled': false},
    ),
    _WebCase(
      'setPenEnabled',
      (c) => c.setPenEnabled(true),
      arguments: const {'enabled': true},
    ),
    _WebCase(
      'setPenStyle',
      (c) => c.setPenStyle(OnyxPenStyle.dash),
      arguments: const {'style': 'DASH'},
    ),
    _WebCase(
      'setPenWidth',
      (c) => c.setPenWidth(6),
      arguments: const {'width': 6.0},
    ),
    _WebCase('clearPen', (c) => c.clearPen(), expectNullArguments: true),
  ];

  group('web_view channel contract (${cases.length} calls)', () {
    for (final c in cases) {
      test(c.method, () async {
        final value = await c.invoke(controller);
        expect(calls, hasLength(1), reason: c.method);
        expect(calls.single.method, c.method);
        if (c.arguments != null) {
          expect(calls.single.arguments, c.arguments, reason: c.method);
        } else if (c.expectNullArguments) {
          expect(calls.single.arguments, isNull, reason: c.method);
        }
        c.verify?.call(value);
      });
    }
  });

  group('web controller edge cases', () {
    test('canGoBack falls back to false on null', () async {
      responses['canGoBack'] = null;
      expect(await controller.canGoBack(), false);
      responses['canGoBack'] = true;
    });

    test('setPenWidth rejects non-positive widths', () {
      expect(() => controller.setPenWidth(0), throwsArgumentError);
    });
  });

  group('native → dart callbacks', () {
    test('stroke callback', () async {
      OnyxPenStroke? received;
      final withCallback = OnyxWebViewController.createForTest(
        7,
        onStroke: (stroke) => received = stroke,
      );
      await withCallback.handleCallForTest(
        const MethodCall('stroke', {
          'isEraser': false,
          'points': <Object?>[
            <String, Object?>{
              'x': 1.0,
              'y': 2.0,
              'pressure': 1.0,
              'size': 0.5,
              'timestamp': 3,
            },
          ],
        }),
      );
      expect(received, isNotNull);
      expect(received!.isEraser, false);
      expect(received!.points.single.y, 2.0);
    });

    test('penExitRequested setter fires, can be cleared', () async {
      var count = 0;
      final withCallback = OnyxWebViewController.createForTest(7);
      withCallback.onPenExitRequested = () => count++;
      await withCallback.handleCallForTest(
        const MethodCall('penExitRequested', null),
      );
      expect(count, 1);
      withCallback.onPenExitRequested = null;
      await withCallback.handleCallForTest(
        const MethodCall('penExitRequested', null),
      );
      expect(count, 1);
      await withCallback.handleCallForTest(const MethodCall('unknown', null));
      expect(count, 1);
    });

    test('malformed stroke payload is reported back to native', () async {
      final withCallback = OnyxWebViewController.createForTest(
        7,
        onStroke: (_) {},
      );
      await expectLater(
        withCallback.handleCallForTest(const MethodCall('stroke', 'not-a-map')),
        throwsStateError,
      );
    });

    test('stroke without a listener is ignored', () async {
      final withCallback = OnyxWebViewController.createForTest(7);
      await withCallback.handleCallForTest(
        const MethodCall('stroke', <String, Object?>{
          'isEraser': false,
          'points': <Object?>[],
        }),
      );
    });
  });

  group('PlatformView creation params', () {
    testWidgets('pen view forwards all creation params', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: OnyxPenView(
              initialStyle: OnyxPenStyle.dash,
              initialStrokeWidth: 7,
              rawRenderEnabled: false,
              inputEnabled: false,
              fingerTouchEnabled: true,
              penUpRefreshEnabled: true,
              penUpRefreshTimeMs: 250,
              disableFingerTouchWhileWriting: false,
              autoPauseEnabled: false,
              regionMode: OnyxPenRegionMode.multi,
              moveEraserEnabled: true,
            ),
          ),
        ),
      );
      final params = tester
          .widget<OnyxPenView>(find.byType(OnyxPenView))
          .creationParamsForTest();
      expect(params['style'], 'DASH');
      expect(params['strokeWidth'], 7.0);
      expect(params['strokeColor'], 0xFF000000);
      expect(params['rawRenderEnabled'], false);
      expect(params['inputEnabled'], false);
      expect(params['fingerTouchEnabled'], true);
      expect(params['penUpRefreshEnabled'], true);
      expect(params['penUpRefreshTimeMs'], 250);
      expect(params['disableFingerTouchWhileWriting'], false);
      expect(params['autoPauseEnabled'], false);
      expect(params['regionMode'], 'MULTI');
      expect(params['moveEraserEnabled'], true);
    });

    testWidgets('pen view uses default creation params', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: OnyxPenView()),
        ),
      );
      final params = tester
          .widget<OnyxPenView>(find.byType(OnyxPenView))
          .creationParamsForTest();
      expect(params['regionMode'], 'SINGLE');
    });

    testWidgets('web view forwards all creation params', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: OnyxWebView(
              initialUrl: 'https://example.com',
              contrastOptimize: true,
              javaScriptEnabled: true,
              penEnabled: true,
              initialPenStyle: OnyxPenStyle.squarePen,
              initialPenWidth: 8,
            ),
          ),
        ),
      );
      final params =
          tester.widget<AndroidView>(find.byType(AndroidView)).creationParams
              as Map;
      expect(params, <String, Object?>{
        'url': 'https://example.com',
        'contrastOptimize': true,
        'javaScriptEnabled': true,
        'penEnabled': true,
        'style': 'SQUARE_PEN',
        'width': 8.0,
      });
    });

    testWidgets('non-Android platforms render placeholders', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              OnyxPenView(),
              OnyxWebView(initialUrl: ''),
            ],
          ),
        ),
      );
      expect(find.text('OnyxPenView 仅支持 Android。'), findsOneWidget);
      expect(find.text('OnyxWebView 仅支持 Android。'), findsOneWidget);
      expect(find.byType(AndroidView), findsNothing);
    });
  });
}
