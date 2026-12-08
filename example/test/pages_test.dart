import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin_example/eink_theme.dart';
import 'package:onyx_device_plugin_example/l10n/app_delegates.dart';
import 'package:onyx_device_plugin_example/l10n/app_localizations.dart';
import 'package:onyx_device_plugin_example/pages/advanced_page.dart';
import 'package:onyx_device_plugin_example/pages/content_page.dart';
import 'package:onyx_device_plugin_example/pages/device_page.dart';
import 'package:onyx_device_plugin_example/pages/eac_page.dart';
import 'package:onyx_device_plugin_example/pages/epd_page.dart';
import 'package:onyx_device_plugin_example/pages/front_light_page.dart';
import 'package:onyx_device_plugin_example/pages/power_page.dart';
import 'package:onyx_device_plugin_example/pages/system_page.dart';

/// Fake platform responses keep page tests independent of a physical device.
const _responses = <String, Object?>{
  'device.getCapabilities': <String, Object?>{
    'isOnyxDevice': false,
    'supportsEpd': false,
    'supportsPen': false,
    'supportsFrontLight': false,
    'supportsWarmAndColdLight': false,
    'supportsEac': false,
    'supportsHighContrast': false,
    'supportsWallpaper': false,
    'supportsShutdownImage': false,
    'isReaderInstalled': false,
    'isSystemLauncherInstalled': false,
    'isSettingsComponentAvailable': false,
  },
  'device.getInfo': <String, Object?>{
    'manufacturer': 'ONYX',
    'brand': 'BOOX',
    'model': 'demo',
    'device': 'onyx',
    'product': 'onyx',
    'androidRelease': '13',
    'sdkInt': 33,
    'packageName': 'com.example.app',
  },
  'device.getStorageInfo': <String, Object?>{
    'externalStoragePath': '/storage/emulated/0',
    'externalStorageState': 'mounted',
    'removableSdCardPath': '',
    'storageRootPath': '',
    'sdkExternalStoragePath': '',
  },
  'device.getFirmwareInfo': '{}',
  'device.getStatus': <String, Object?>{
    'serial': 'demo',
    'cpuId': '',
    'uniqueId': '',
    'applicationName': '',
    'applicationFingerprint': '',
    'batteryPercent': 50,
    'densityDpi': 320,
    'statusBarHeight': 24,
    'isInteractive': true,
    'isLandscape': false,
    'autoRotationEnabled': false,
    'multiWindow': false,
    'fingerprintSupported': false,
  },
  'epd.getRefreshMode': 'NORMAL',
  'epd.isHighContrastEnabled': false,
  'epd.getStatus': <String, Object?>{
    'supportRegal': false,
    'regalEnabled': false,
    'usingRegal': false,
    'nightModeSupported': false,
    'inFastMode': false,
    'inSystemFastMode': false,
    'ctpPowerOn': false,
    'emtpPowerOn': false,
    'gcInterval': 5,
  },
  'epd.getScreenMetrics': <String, Object?>{
    'epdWidth': 0,
    'epdHeight': 0,
    'touchWidth': 0,
    'touchHeight': 0,
    'rawTouchMatrix': <Object?>[0, 0, 0, 0, 0, 0, 0, 0, 0],
  },
  'frontLight.getState': <String, Object?>{
    'type': 'FL',
    'channels': <Object?>[],
  },
  'frontLight.canWriteSettings': false,
  'frontLight.getChannelDetail': <String, Object?>{
    'type': 0,
    'value': 0,
    'values': <Object?>[],
    'index': 0,
    'maxIndex': 0,
    'isOn': false,
  },
  'system.isFullScreen': false,
  'system.getRotation': 0,
  'system.getDisplayRotation': 0,
  'eac.getStatus': <String, Object?>{
    'supported': false,
    'enabled': false,
    'hookEpdc': false,
    'refreshConfigEnabled': false,
    'followSystemRotation': false,
  },
  'power.isWakeLockHeld': false,
  'dictionary.query': <String, Object?>{'state': 0, 'entries': <Object?>[]},
  'reader.queryProgress': '',
  'device.getHardwareStatus': <String, Object?>{
    'hasWifi': true,
    'hasBluetooth': true,
    'hasAudio': false,
    'activePenEnable': false,
    'activePenSupported': false,
    'activePenBatteryLevel': 0,
    'activePenMacAddress': '',
    'activePenHapticType': 0,
    'activePenHapticStrength': 0,
    'penHapticEnabled': false,
    'wirelessCharging': false,
    'wirelessChargingBatteryLevel': 0,
    'powerSavedMode': false,
    'hallControl': false,
    'touchpadEnable': false,
    'tfCard': false,
    'usbStorage': false,
    'primaryStorageRemovable': false,
    'ipAddress': '',
    'bluetoothAddress': '',
    'powerOffTimeout': 0,
    'standbyTimeout': 0,
  },
  'device.getNetworkStatus': <String, Object?>{
    'connected': false,
    'wifiConnected': false,
    'wifiEnabled': false,
    'mobileDataEnabled': false,
    'ssid': '',
    'bssid': '',
    'macAddress': '',
    'signalLevel': 0,
    'linkSpeedMbps': 0,
  },
  'frontLight.getDetail': <String, Object?>{
    'brightnessMinimum': 0,
    'brightnessMaximum': 100,
    'brightness': 0,
    'valueMin': 0,
    'valueMax': 10,
    'lightOn': false,
    'hasFl': false,
    'hasCtm': false,
    'warmLightOn': false,
    'coldLightOn': false,
    'warmConfigValue': 0,
    'coldConfigValue': 0,
    'warmValues': <Object?>[],
    'coldValues': <Object?>[],
    'valueList': <Object?>[],
  },
  'screenResource.getScreenSaverConfig': <String, Object?>{
    'name': '',
    'targetFormat': '',
    'targetDir': '',
    'initialNumber': 0,
    'picRotateDegrees': 0,
    'sourcePicPath': '',
    'targetPicPath': '',
    'fullScreenPhysicalHeight': 0,
    'fullScreenPhysicalWidth': 0,
    'convertToGrayScale': false,
  },
  'epd.getSystemUpdateMode': 'NORMAL',
  'epd.getAppRefreshMode': 'NORMAL',
  'system.getInversion': false,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('onyx_device_plugin');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(channel, (call) async {
      return _responses[call.method];
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildEinkTheme(Brightness.light),
        locale: const Locale('zh'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);

    // E-ink pages must not contain continuously animating widgets or snackbars.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(RefreshIndicator), findsNothing);
    expect(find.byType(ExpansionTile), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(SwitchListTile), findsNothing);
  }

  final pages = <String, Widget>{
    'device page': const DevicePage(),
    'epd page': const EpdPage(),
    'front light page': const FrontLightPage(),
    'system page': const SystemPage(),
    'content page': const ContentPage(),
    'eac page': const EacPage(),
    'power page': const PowerPage(),
    'advanced page': const AdvancedPage(),
  };

  for (final entry in pages.entries) {
    testWidgets('${entry.key} renders with fake platform responses', (
      tester,
    ) async {
      await pumpPage(tester, entry.value);
    });
  }
}
