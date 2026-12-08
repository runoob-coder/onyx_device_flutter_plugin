import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';
import 'package:onyx_device_plugin/onyx_device_plugin_platform_interface.dart';
import 'package:onyx_device_plugin/onyx_device_plugin_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockOnyxDevicePluginPlatform
    with MockPlatformInterfaceMixin
    implements OnyxDevicePluginPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<T?> invokeMethod<T>(String method, [Map<String, Object?>? arguments]) {
    if (method == 'device.getInfo') {
      return Future.value(
        <String, Object?>{
          'manufacturer': 'ONYX',
          'brand': 'BOOX',
          'model': 'Tab Ultra C',
          'device': 'onyx',
          'product': 'onyx',
          'androidRelease': '13',
          'sdkInt': 33,
          'packageName': 'com.example.app',
        } as T?,
      );
    }
    if (method == 'penView.getMaxTouchPressure') {
      return Future.value(1.5 as T?);
    }
    throw UnimplementedError();
  }
}

void main() {
  final OnyxDevicePluginPlatform initialPlatform =
      OnyxDevicePluginPlatform.instance;

  test('$MethodChannelOnyxDevicePlugin is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelOnyxDevicePlugin>());
  });

  test('getPlatformVersion', () async {
    OnyxDevicePlugin onyxDevicePlugin = OnyxDevicePlugin();
    MockOnyxDevicePluginPlatform fakePlatform = MockOnyxDevicePluginPlatform();
    OnyxDevicePluginPlatform.instance = fakePlatform;

    expect(await onyxDevicePlugin.getPlatformVersion(), '42');
  });

  test('device module is exposed by the plugin facade', () async {
    OnyxDevicePluginPlatform.instance = MockOnyxDevicePluginPlatform();
    final plugin = OnyxDevicePlugin();

    expect(plugin.device, isA<OnyxDeviceApi>());
    expect(plugin.epd, isA<OnyxEpdApi>());
    expect(plugin.frontLight, isA<OnyxFrontLightApi>());
    expect(plugin.system, isA<OnyxSystemApi>());
    expect(plugin.dictionary, isA<OnyxDictionaryApi>());
    expect(plugin.screenResource, isA<OnyxScreenResourceApi>());
    expect(plugin.reader, isA<OnyxReaderApi>());
    expect(plugin.eac, isA<OnyxEacApi>());
    expect(plugin.power, isA<OnyxPowerApi>());

    final info = await plugin.device.getDeviceInfo();
    expect(info.manufacturer, 'ONYX');
    expect(info.model, 'Tab Ultra C');
  });

  test('pen enums carry stable native names', () {
    expect(OnyxPenStyle.charcoalV2.nativeName, 'CHARCOAL_V2');
    expect(OnyxPenStyle.dash.nativeName, 'DASH');
    expect(OnyxPenStyle.squarePen.nativeName, 'SQUARE_PEN');
    expect(OnyxPenFingerState.drawing.nativeName, 'PEN_DRAWING');
    expect(OnyxPenRegionMode.multi.nativeName, 'MULTI');
  });

  test('pen stroke model parses platform payloads', () {
    final stroke = OnyxPenStroke.fromMap(<String, Object?>{
      'isEraser': true,
      'points': <Object?>[
        <String, Object?>{
          'x': 1.5,
          'y': 2.0,
          'pressure': 0.5,
          'size': 0.1,
          'timestamp': 99,
        },
      ],
    });
    expect(stroke.isEraser, true);
    expect(stroke.points.single.x, 1.5);
    expect(stroke.points.single.timestamp, 99);
  });

  test('pen active payload parses as a point', () {
    final point = OnyxPenPoint.fromMap(<String, Object?>{
      'x': 12.0,
      'y': 8.0,
      'pressure': 0.4,
      'size': 0.2,
      'timestamp': 123,
    });
    expect(point.x, 12.0);
    expect(point.timestamp, 123);
  });

  testWidgets('pen view forwards the initial region mode', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: OnyxPenView(regionMode: OnyxPenRegionMode.multi)),
      ),
    );
    final view = tester.widget<OnyxPenView>(find.byType(OnyxPenView));
    expect(view.creationParamsForTest()['regionMode'], 'MULTI');
  });

  testWidgets('web view forwards the initial pen style and width', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: OnyxWebView(
            initialUrl: '',
            initialPenStyle: OnyxPenStyle.squarePen,
            initialPenWidth: 7,
          ),
        ),
      ),
    );
    final view = tester.widget<AndroidView>(find.byType(AndroidView));
    final params = view.creationParams as Map;
    expect(params['style'], 'SQUARE_PEN');
    expect(params['width'], 7);
  });

  test('latest SDK enums carry stable native names', () {
    expect(OnyxStrokeFilterAlgorithm.rdp.nativeName, 'RDP');
    expect(OnyxStrokeFilterAlgorithm.uniform.nativeName, 'UNIFORM');
    expect(OnyxManagedPenPhase.down.nativeName, 'DOWN');
    expect(OnyxManagedPenPhase.up.nativeName, 'UP');
  });

  test('latest SDK region models serialise for the channel', () {
    const rect = OnyxRect(1, 2, 30, 40);
    expect(rect.toMap(), <String, Object?>{
      'left': 1.0,
      'top': 2.0,
      'right': 30.0,
      'bottom': 40.0,
    });
    const config = OnyxStrokeRegionConfig(
      strokeStyle: 5,
      strokeWidth: 4,
      params: <double>[1, 2],
    );
    final map = config.toMap();
    expect(map['strokeStyle'], 5);
    expect(map['strokeWidth'], 4.0);
    expect(map['params'], <double>[1, 2]);
    expect(map['eraserEnabled'], false);
  });

  test('stroke filter result parses native payloads', () {
    final result = OnyxStrokeFilterResult.fromMap(<String, Object?>{
      'points': <Object?>[
        <String, Object?>{
          'x': 1.5,
          'y': 2.0,
          'pressure': 0.5,
          'size': 0.1,
          'timestamp': 99,
        },
      ],
      'originalCount': 12,
      'filteredCount': 1,
    });
    expect(result.originalCount, 12);
    expect(result.filteredCount, 1);
    expect(result.points.single.x, 1.5);
  });

  test('EPD enums cover the full SDK UpdateMode names', () {
    expect(OnyxUpdateMode.values.length, 18);
    expect(OnyxUpdateMode.regalPlus.nativeName, 'REGAL_PLUS');
    expect(
      OnyxUpdateMode.handwritingRepaint.nativeName,
      'HAND_WRITING_REPAINT_MODE',
    );
    expect(OnyxEpdFeature.screenHandWriting.nativeName, 'SCREEN_HAND_WRITING');
    expect(OnyxPointMapping.toRawTouch.nativeName, 'TO_RAW_TOUCH');
  });

  test('EPD and device status models parse native payloads', () {
    final epd = OnyxEpdStatus.fromMap(<String, Object?>{
      'supportRegal': true,
      'regalEnabled': false,
      'usingRegal': false,
      'nightModeSupported': true,
      'inFastMode': false,
      'inSystemFastMode': false,
      'ctpPowerOn': true,
      'emtpPowerOn': false,
      'gcInterval': 5,
    });
    expect(epd.supportRegal, true);
    expect(epd.gcInterval, 5);
    final metrics = OnyxScreenMetrics.fromMap(<String, Object?>{
      'epdWidth': 1404,
      'epdHeight': 1872,
      'touchWidth': 1404,
      'touchHeight': 1872,
      'rawTouchMatrix': <Object?>[1, 0, 0, 0, 1, 0, 0, 0, 1],
    });
    expect(metrics.epdWidth, 1404);
    expect(metrics.rawTouchMatrix.length, 9);
    final device = OnyxDeviceStatus.fromMap(<String, Object?>{
      'serial': 'ABC',
      'batteryPercent': 80,
      'densityDpi': 320,
      'isInteractive': true,
    });
    expect(device.serial, 'ABC');
    expect(device.batteryPercent, 80);
    expect(device.isInteractive, true);
    expect(device.cpuId, '');
  });

  test('pen options and light channel detail serialise/parse', () {
    const options = OnyxPenOptions(
      sideBtnErase: true,
      fingerTouchPressure: 0.8,
    );
    final map = options.toMap();
    expect(map['sideBtnErase'], true);
    expect(map['fingerTouchPressure'], 0.8);
    expect(map.containsKey('postInputEvent'), false);
    final detail = OnyxLightChannelDetail.fromMap(<String, Object?>{
      'type': 1,
      'value': 42,
      'values': <Object?>[0, 21, 42],
      'index': 2,
      'maxIndex': 2,
      'isOn': true,
    });
    expect(detail.values, <int>[0, 21, 42]);
    expect(detail.index, 2);
  });
}
