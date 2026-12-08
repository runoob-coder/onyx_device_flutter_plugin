import 'package:onyx_device_plugin/onyx_device_plugin_method_channel.dart';
import 'package:onyx_device_plugin/onyx_device_plugin_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Records one platform call for channel name and argument assertions.
class RecordedCall {
  const RecordedCall(this.method, this.arguments);

  final String method;
  final Map<String, Object?>? arguments;
}

/// Fake platform that records calls and returns canned responses by method name.
class RecordingPlatform
    with MockPlatformInterfaceMixin
    implements OnyxDevicePluginPlatform {
  final List<RecordedCall> calls = <RecordedCall>[];

  /// Returns a configured response, or [defaultResponse] when absent.
  final Map<String, Object?> responses = <String, Object?>{};
  Object? defaultResponse;

  /// Makes a method throw so error propagation can be verified.
  final Map<String, Object> failures = <String, Object>{};

  RecordedCall get last => calls.last;
  RecordedCall get only {
    expectSingleCall();
    return calls.single;
  }

  void expectSingleCall() {
    if (calls.length != 1) {
      throw StateError(
        'Expected exactly one platform call, got ${calls.length}.',
      );
    }
  }

  void reset() => calls.clear();

  @override
  Future<T?> invokeMethod<T>(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    calls.add(RecordedCall(method, arguments));
    final failure = failures[method];
    if (failure != null) throw failure;
    final value = responses.containsKey(method)
        ? responses[method]
        : defaultResponse;
    return value as T?;
  }

  @override
  Future<String?> getPlatformVersion() async {
    calls.add(const RecordedCall('getPlatformVersion', null));
    return 'Android 13';
  }
}

/// Restores the real platform implementation to avoid cross-test pollution.
void restorePlatform() {
  OnyxDevicePluginPlatform.instance = MethodChannelOnyxDevicePlugin();
}

/// Common native response fixtures shared by API contract tests.
class FakePayloads {
  static const capabilities = <String, Object?>{
    'isOnyxDevice': true,
    'supportsEpd': true,
    'supportsPen': true,
    'supportsFrontLight': true,
    'supportsWarmAndColdLight': true,
    'supportsEac': true,
    'supportsHighContrast': true,
    'supportsWallpaper': true,
    'supportsShutdownImage': true,
    'isReaderInstalled': true,
    'isSystemLauncherInstalled': true,
    'isSettingsComponentAvailable': true,
  };

  static const deviceInfo = <String, Object?>{
    'manufacturer': 'ONYX',
    'brand': 'BOOX',
    'model': 'Tab Ultra C',
    'device': 'onyx',
    'product': 'onyx',
    'androidRelease': '13',
    'sdkInt': 33,
    'packageName': 'com.example.app',
  };

  static const storageInfo = <String, Object?>{
    'externalStoragePath': '/storage/emulated/0',
    'externalStorageState': 'mounted',
    'removableSdCardPath': '',
    'storageRootPath': '/storage',
    'sdkExternalStoragePath': '/storage/emulated/0',
  };

  static const frontLightState = <String, Object?>{
    'type': 'WARM_AND_COLD',
    'channels': <Object?>[
      <String, Object?>{
        'channel': 'WARM',
        'value': 12,
        'max': 100,
        'isOn': true,
      },
    ],
  };

  static const dictionaryResult = <String, Object?>{
    'state': 1,
    'entries': <Object?>[
      <String, Object?>{
        'state': 1,
        'dictionaryName': 'demo',
        'keyword': 'hello',
        'explanation': 'greeting',
      },
    ],
  };

  static const eacStatus = <String, Object?>{
    'supported': true,
    'enabled': true,
    'hookEpdc': false,
    'refreshConfigEnabled': true,
    'followSystemRotation': false,
  };

  static const deviceStatus = <String, Object?>{
    'serial': 'ABC123',
    'cpuId': 'cpu',
    'uniqueId': 'uid',
    'applicationName': 'demo',
    'applicationFingerprint': 'fp',
    'batteryPercent': 80,
    'densityDpi': 320,
    'statusBarHeight': 24,
    'isInteractive': true,
    'isLandscape': false,
    'autoRotationEnabled': true,
    'multiWindow': false,
    'fingerprintSupported': true,
  };

  static const epdStatus = <String, Object?>{
    'supportRegal': true,
    'regalEnabled': true,
    'usingRegal': false,
    'nightModeSupported': true,
    'inFastMode': false,
    'inSystemFastMode': false,
    'ctpPowerOn': true,
    'emtpPowerOn': false,
    'gcInterval': 5,
  };

  static const screenMetrics = <String, Object?>{
    'epdWidth': 1404,
    'epdHeight': 1872,
    'touchWidth': 1404,
    'touchHeight': 1872,
    'rawTouchMatrix': <Object?>[1, 0, 0, 0, 1, 0, 0, 0, 1],
  };

  static const globalContrast = <String, Object?>{
    'level': 4,
    'maxLevel': 10,
    'highContrastEnabled': false,
  };

  static const lightChannelDetail = <String, Object?>{
    'type': 1,
    'value': 42,
    'values': <Object?>[0, 21, 42],
    'index': 2,
    'maxIndex': 2,
    'isOn': true,
  };

  static const frontLightDetail = <String, Object?>{
    'brightnessMinimum': 1,
    'brightnessMaximum': 100,
    'brightness': 50,
    'valueMin': 0,
    'valueMax': 20,
    'lightOn': true,
    'hasFl': true,
    'hasCtm': false,
    'warmLightOn': false,
    'coldLightOn': false,
    'warmConfigValue': 8,
    'coldConfigValue': 9,
    'warmValues': <Object?>[1, 2],
    'coldValues': <Object?>[3, 4],
    'valueList': <Object?>[0, 10, 20],
  };

  static const hardwareStatus = <String, Object?>{
    'hasWifi': true,
    'hasBluetooth': true,
    'hasAudio': false,
    'activePenEnable': true,
    'activePenSupported': true,
    'activePenBatteryLevel': 77,
    'activePenMacAddress': 'AA:BB',
    'activePenHapticType': 2,
    'activePenHapticStrength': 3,
    'penHapticEnabled': true,
    'wirelessCharging': true,
    'wirelessChargingBatteryLevel': 60,
    'powerSavedMode': false,
    'hallControl': true,
    'touchpadEnable': false,
    'tfCard': true,
    'usbStorage': false,
    'primaryStorageRemovable': false,
    'ipAddress': '192.168.1.2',
    'bluetoothAddress': 'CC:DD',
    'powerOffTimeout': 30,
    'standbyTimeout': 15,
  };

  static const networkStatus = <String, Object?>{
    'connected': true,
    'wifiConnected': true,
    'wifiEnabled': true,
    'mobileDataEnabled': false,
    'ssid': 'demo',
    'bssid': 'AA:BB',
    'macAddress': 'AA:BB',
    'signalLevel': 3,
    'linkSpeedMbps': 72,
  };

  static const environmentPaths = <String, Object?>{
    'storageRoot': '/storage',
    'externalStorage': '/storage/emulated/0',
    'removableSdCard': '/storage/sdcard1',
    'appData': '/data/demo',
    'appFiles': '/data/demo/files',
    'appCache': '/data/demo/cache',
    'download': '/sdcard/Download',
    'books': '/sdcard/Books',
    'documents': '/sdcard/Documents',
  };

  static const screenSaverConfig = <String, Object?>{
    'name': 'demo',
    'targetFormat': 'png',
    'targetDir': '/sdcard/screensaver',
    'initialNumber': 1,
    'picRotateDegrees': 90,
    'sourcePicPath': '/sdcard/src',
    'targetPicPath': '/sdcard/out',
    'fullScreenPhysicalHeight': 1872,
    'fullScreenPhysicalWidth': 1404,
    'convertToGrayScale': true,
  };

  static const firmwareUpdate = <String, Object?>{
    'available': true,
    'valid': true,
    'fingerprint': 'onyx/demo:13',
    'url': 'https://example.com/fw.zip',
    'changeLog': ' fixes',
  };
}
