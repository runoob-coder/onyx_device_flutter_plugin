// Device integration tests: read-only queries, reversible writes, error paths and PlatformViews.
//
// Run: cd example && flutter test integration_test -d <deviceId>
// Side-effect cases that open system UI or change resources are skipped by default.
// Set --dart-define=ONYX_DESTRUCTIVE_TESTS=true to run them.
//
// Read-only queries also run on non-BOOX devices; device-specific cases print SKIP.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

const plugin = OnyxDevicePlugin();
const bool destructive = bool.fromEnvironment('ONYX_DESTRUCTIVE_TESTS');

late bool onOnyxDevice;
late bool frontLightAvailable;
late bool eacAvailable;

/// Allows structured platform errors, but no uncaught Dart exceptions.
Future<void> expectCall(
  String label,
  Future<void> Function() action, {
  CodeMatcher? codeMatcher,
}) async {
  try {
    await action();
  } on PlatformException catch (error) {
    debugPrint('[$label] structured error: ${error.code} ${error.message}');
    expect(error.code, isNotEmpty, reason: '$label 返回了空的错误码');
    if (codeMatcher != null) codeMatcher(error.code);
  }
}

typedef CodeMatcher = void Function(String code);

void skipUnlessOnyx(String label) {
  if (!onOnyxDevice) {
    debugPrint('SKIP $label: 非文石设备，跳过设备相关能力');
  }
}

void skipUnlessDestructive(String label) {
  if (!destructive) {
    debugPrint('SKIP $label: 需要 --dart-define=ONYX_DESTRUCTIVE_TESTS=true');
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final capabilities = await plugin.device.getCapabilities();
    onOnyxDevice = capabilities.isOnyxDevice;
    frontLightAvailable = capabilities.supportsFrontLight;
    eacAvailable = capabilities.supportsEac;
    debugPrint(
      'DEVICE isOnyx=$onOnyxDevice frontLight=$frontLightAvailable '
      'eac=$eacAvailable destructive=$destructive',
    );
  });

  group('A. smoke / 只读查询', () {
    testWidgets('getPlatformVersion', (tester) async {
      final version = await plugin.getPlatformVersion();
      expect(version, isNotNull);
      expect(version, isNotEmpty);
    });

    testWidgets('device.getInfo', (tester) async {
      final info = await plugin.device.getDeviceInfo();
      expect(info.manufacturer, isA<String>());
      expect(info.packageName, isNotEmpty);
      expect(info.sdkInt, greaterThan(0));
    });

    testWidgets('device.getCapabilities / getStatus', (tester) async {
      final capabilities = await plugin.device.getCapabilities();
      expect(capabilities.isOnyxDevice, isA<bool>());
      final status = await plugin.device.getStatus();
      expect(status.batteryPercent, inInclusiveRange(0, 100));
    });

    testWidgets('device.getStorageInfo', (tester) async {
      final storage = await plugin.device.getStorageInfo();
      expect(storage.externalStoragePath, isNotEmpty);
      expect(storage.externalStorageState, isA<String>());
    });

    testWidgets('device.getFirmwareInfoJson / getSystemProperty', (
      tester,
    ) async {
      await expectCall('getFirmwareInfoJson', () async {
        await plugin.device.getFirmwareInfoJson();
      });
      await expectCall('getSystemProperty', () async {
        await plugin.device.getSystemProperty('ro.product.model');
      });
    });

    testWidgets('epd status / metrics / contrast / refresh mode', (
      tester,
    ) async {
      skipUnlessOnyx('EPD 状态');
      await expectCall('epd.getStatus', () async {
        final status = await plugin.epd.getStatus();
        expect(status.gcInterval, greaterThanOrEqualTo(0));
      });
      await expectCall('epd.getScreenMetrics', () async {
        final metrics = await plugin.epd.getScreenMetrics();
        expect(metrics.rawTouchMatrix, hasLength(9));
      });
      await expectCall('epd.getGlobalContrast', () async {
        final contrast = await plugin.epd.getGlobalContrast();
        expect(contrast.maxLevel, greaterThanOrEqualTo(0));
      });
      await expectCall('epd.getRefreshMode', () async {
        expect(await plugin.epd.getRefreshMode(), isA<OnyxRefreshMode>());
      });
      await expectCall('epd.isHighContrastEnabled', () async {
        expect(await plugin.epd.isHighContrastEnabled(), isA<bool>());
      });
    });

    testWidgets('frontLight state / channel detail', (tester) async {
      if (!frontLightAvailable) {
        debugPrint('SKIP frontLight: 设备不支持前光');
        return;
      }
      await expectCall('frontLight.getState', () async {
        expect(await plugin.frontLight.getState(), isA<OnyxFrontLightState>());
      });
      await expectCall('frontLight.canWriteSettings', () async {
        expect(await plugin.frontLight.canWriteSystemSettings(), isA<bool>());
      });
      await expectCall('frontLight.getChannelDetail', () async {
        await plugin.frontLight.getChannelDetail(OnyxLightChannel.frontLight);
      });
    });

    testWidgets('system read-only state', (tester) async {
      await expectCall('system.isFullScreen', () async {
        expect(await plugin.system.isFullScreen(), isA<bool>());
      });
      await expectCall('system.getRotation', () async {
        expect(await plugin.system.getRotation(), isA<int>());
      });
      await expectCall('system.getDisplayRotation', () async {
        expect(await plugin.system.getDisplayRotation(), isA<int>());
      });
    });

    testWidgets('eac status / power wake lock state', (tester) async {
      if (eacAvailable) {
        await expectCall('eac.getStatus', () async {
          expect(await plugin.eac.getStatus(), isA<OnyxEacStatus>());
        });
      }
      expect(await plugin.power.isWakeLockHeld(), isA<bool>());
    });

    testWidgets('dictionary / screen resource read-only checks', (
      tester,
    ) async {
      await expectCall('dictionary.query', () async {
        expect(
          await plugin.dictionary.query('hello'),
          isA<OnyxDictionaryResult>(),
        );
      });
      await expectCall('screenResource.checkImageFile', () async {
        expect(
          await plugin.screenResource.checkImageFile('/definitely/missing.png'),
          isA<bool>(),
        );
      });
    });

    testWidgets('advanced read-only APIs', (tester) async {
      await expectCall('device.getHardwareStatus', () async {
        final status = await plugin.device.getHardwareStatus();
        expect(status.hasWifi, isA<bool>());
        expect(status.activePenBatteryLevel, isA<int>());
      });
      await expectCall('device.getEnvironmentPaths', () async {
        final paths = await plugin.device.getEnvironmentPaths();
        expect(paths.storageRoot, isA<String>());
      });
      await expectCall('device.getNetworkStatus', () async {
        final network = await plugin.device.getNetworkStatus();
        expect(network.connected, isA<bool>());
      });
      await expectCall('epd.getSystemUpdateMode', () async {
        expect(await plugin.epd.getSystemUpdateMode(), isA<OnyxUpdateMode>());
      });
      await expectCall('epd.getAppRefreshMode', () async {
        expect(await plugin.epd.getAppRefreshMode(), isA<OnyxUpdateOption>());
      });
      await expectCall('epd.isDeepGcMode', () async {
        expect(await plugin.epd.isDeepGcMode(), isA<bool>());
      });
      await expectCall('frontLight.getDetail', () async {
        final detail = await plugin.frontLight.getDetail();
        expect(detail.brightnessMaximum, isA<int>());
      });
      await expectCall('screenResource.getScreenSaverConfig', () async {
        final config = await plugin.screenResource.getScreenSaverConfig();
        expect(config.name, isA<String>());
      });
      await expectCall('system.getInversion', () async {
        expect(await plugin.system.getInversion(), isA<bool>());
      });
    });
  });

  group('B. 可恢复的写操作（真机）', () {
    testWidgets('epd refresh controls', (tester) async {
      if (!onOnyxDevice) return;
      await expectCall(
        'epd.setRefreshMode',
        () => plugin.epd.setRefreshMode(OnyxRefreshMode.normal),
      );
      await expectCall('epd.setGcInterval', () => plugin.epd.setGcInterval(5));
      await expectCall('epd.partialRefresh', () => plugin.epd.partialRefresh());
      await expectCall('epd.fullRefresh', () => plugin.epd.fullRefresh());
      await expectCall(
        'epd.setAnimationMode',
        () => plugin.epd.setAnimationMode(false),
      );
      await expectCall(
        'epd.setAppUpdateMode',
        () => plugin.epd.setAppUpdateMode(OnyxAppUpdateMode.normal),
      );
      await expectCall(
        'epd.setTransientUpdate',
        () => plugin.epd.setTransientUpdate(false),
      );
      await expectCall('epd.applyGCOnce', () => plugin.epd.applyGCOnce());
      await expectCall(
        'epd.waitForUpdateFinished',
        () => plugin.epd.waitForUpdateFinished(),
      );
    });

    testWidgets('epd display tuning and feature switches', (tester) async {
      if (!onOnyxDevice) return;
      await expectCall(
        'epd.setDitherEnabled',
        () => plugin.epd.setDitherEnabled(false),
      );
      await expectCall(
        'epd.setDisplayBrightness',
        () => plugin.epd.setDisplayBrightness(50),
      );
      await expectCall(
        'epd.setDisplaySaturation',
        () => plugin.epd.setDisplaySaturation(50),
      );
      await expectCall(
        'epd.applyDisplayTuning',
        () => plugin.epd.applyDisplayTuning(monoLevel: 0),
      );
      await expectCall(
        'epd.refreshWithMode',
        () => plugin.epd.refreshWithMode(OnyxUpdateMode.gc),
      );
      await expectCall(
        'epd.setViewUpdateMode',
        () => plugin.epd.setViewUpdateMode(null),
      );
      await expectCall(
        'epd.setFeature',
        () => plugin.epd.setFeature(OnyxEpdFeature.regal, enabled: false),
      );
      await expectCall(
        'epd.setHighContrastEnabled',
        () => plugin.epd.setHighContrastEnabled(false),
      );
      await expectCall(
        'epd.setGlobalContrast',
        () => plugin.epd.setGlobalContrast(0),
      );
      await expectCall('epd.setUpRegalPlus', () => plugin.epd.setUpRegalPlus());
      await expectCall(
        'epd.holdDisplay',
        () => plugin.epd.holdDisplay(hold: false, mode: OnyxUpdateMode.none),
      );
    });

    testWidgets('frontLight setters (restores previous value)', (tester) async {
      if (!frontLightAvailable) return;
      await expectCall('frontLight.setState', () async {
        final state = await plugin.frontLight.getState();
        for (final channel in state.channels) {
          await plugin.frontLight.setValue(channel.channel, channel.value);
          await plugin.frontLight.setChannelValue(
            channel.channel,
            channel.value,
          );
          await plugin.frontLight.setChannelPower(
            channel.channel,
            on: channel.isOn,
          );
          await plugin.frontLight.toggle(channel.channel);
          await plugin.frontLight.toggle(channel.channel);
        }
      });
    });

    testWidgets('eac setters', (tester) async {
      if (!eacAvailable) return;
      await expectCall('eac.setters', () async {
        final status = await plugin.eac.getStatus();
        await plugin.eac.setSupported(status.supported);
        await plugin.eac.setEnabled(status.enabled);
        await plugin.eac.setRefreshConfigEnabled(status.refreshConfigEnabled);
        await plugin.eac.setFollowSystemRotation(status.followSystemRotation);
      });
    });

    testWidgets('wake lock acquire / query / release', (tester) async {
      await expectCall(
        'power.acquireWakeLock',
        () => plugin.power.acquireWakeLock(
          'onyx_integration_test',
          durationMs: 1000,
        ),
      );
      expect(await plugin.power.isWakeLockHeld(), isA<bool>());
      await expectCall(
        'power.releaseWakeLock',
        () => plugin.power.releaseWakeLock(),
      );
      await expectCall(
        'power.acquireInfiniteWakeLock',
        () => plugin.power.acquireInfiniteWakeLock(),
      );
      await expectCall(
        'power.forceReleaseWakeLock',
        () => plugin.power.forceReleaseWakeLock(),
      );
    });

    testWidgets('system non-UI setters and broadcasts', (tester) async {
      if (!onOnyxDevice) return;
      await expectCall(
        'system.setFullScreen',
        () => plugin.system.setFullScreen(false),
      );
      await expectCall(
        'system.setRotation',
        () => plugin.system.setRotation(0),
      );
      await expectCall(
        'system.setStatusBarEnabled',
        () => plugin.system.setStatusBarEnabled(true),
      );
      await expectCall(
        'system.followSystemRotation',
        () => plugin.system.followSystemRotation(0),
      );
      await expectCall(
        'system.setThreePointGestureEnabled',
        () => plugin.system.setThreePointGestureEnabled(true),
      );
      await expectCall(
        'system.sendNoteSplitScreenState',
        () => plugin.system.sendNoteSplitScreenState(false),
      );
      await expectCall(
        'system.sendRefreshLibraryBroadcast',
        () => plugin.system.sendRefreshLibraryBroadcast(),
      );
      await expectCall(
        'system.requestNoteKcbData',
        () => plugin.system.requestNoteKcbData(),
      );
      await expectCall(
        'system.setAppOptimize',
        () => plugin.system.setAppOptimize(
          packageName: 'com.example.app',
          fullScreen: false,
        ),
      );
    });

    testWidgets('advanced EPD setters are reachable', (tester) async {
      if (!onOnyxDevice) return;
      await expectCall(
        'epd.setPainterStyle',
        () => plugin.epd.setPainterStyle(false),
      );
      await expectCall(
        'epd.setUpdListSize',
        () => plugin.epd.setUpdListSize(8),
      );
      await expectCall(
        'epd.resetUpdListSize',
        () => plugin.epd.resetUpdListSize(),
      );
      await expectCall('epd.resetEpdPost', () => plugin.epd.resetEpdPost());
      await expectCall('epd.gcRefresh', () => plugin.epd.gcRefresh());
    });
  });

  group('C. Dart 参数校验与原生结构化错误', () {
    testWidgets('argument validation happens before the channel call', (
      tester,
    ) async {
      expect(() => plugin.epd.setGcInterval(0), throwsArgumentError);
      expect(() => plugin.system.setRotation(45), throwsArgumentError);
      expect(() => plugin.dictionary.query(' '), throwsArgumentError);
      expect(
        () => plugin.power.acquireWakeLock('tag', durationMs: -1),
        throwsArgumentError,
      );
    });
  });

  group('D. 有副作用用例（默认跳过）', () {
    testWidgets('system UI intents', (tester) async {
      skipUnlessDestructive('system UI intents');
      if (!destructive || !onOnyxDevice) return;
      await expectCall(
        'system.openSetting',
        () => plugin.system.openSetting(OnyxSettingPage.network),
      );
      await expectCall(
        'system.openModule',
        () => plugin.system.openModule(OnyxSystemModule.library),
      );
      await expectCall(
        'system.showVolumePanel',
        () => plugin.system.showVolumePanel(),
      );
      await expectCall(
        'frontLight.showSystemPanel',
        () => plugin.frontLight.showSystemPanel(),
      );
      await expectCall(
        'frontLight.openWriteSettingsPermission',
        () => plugin.frontLight.openWriteSettingsPermission(),
      );
    });

    testWidgets('reader / screen resource / firmware', (tester) async {
      skipUnlessDestructive('reader and system resources');
      if (!destructive || !onOnyxDevice) return;
      await expectCall(
        'reader.queryProgress',
        () => plugin.reader.queryProgress('/sdcard/book.pdf'),
      );
      await expectCall(
        'reader.restartReaderProcess',
        () => plugin.reader.restartReaderProcess(),
      );
      await expectCall(
        'screenResource.setImage',
        () => plugin.screenResource.setImage(
          OnyxScreenResource.screensaver,
          '/sdcard/screensaver.png',
        ),
      );
    });
  });
}
