import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';
import 'package:onyx_device_plugin/onyx_device_plugin_platform_interface.dart';

import 'helpers/fake_platform.dart';

/// A main-channel contract case: invokes an API and checks method, arguments and result.
class _Case {
  const _Case(
    this.name,
    this.method,
    this.invoke, {
    this.arguments,
    this.expectNullArguments = false,
    this.response,
    this.verify,
  });

  final String name;
  final String method;
  final Future<dynamic> Function() invoke;
  final Map<String, Object?>? arguments;
  final bool expectNullArguments;
  final Object? response;
  final void Function(Object? value)? verify;

  /// Test names may carry a suffix; the token before the space is the channel method.
  String get channelMethod => method.split(' ').first;
}

void main() {
  const plugin = OnyxDevicePlugin();
  late RecordingPlatform platform;

  setUp(() {
    platform = RecordingPlatform();
    OnyxDevicePluginPlatform.instance = platform;
  });

  tearDown(restorePlatform);

  final cases = <_Case>[
    // device（7）
    _Case(
      'device.getCapabilities',
      'device.getCapabilities',
      () => plugin.device.getCapabilities(),
      expectNullArguments: true,
      response: FakePayloads.capabilities,
      verify: (v) => expect((v! as OnyxCapabilities).isOnyxDevice, true),
    ),
    _Case(
      'device.getInfo',
      'device.getInfo',
      () => plugin.device.getDeviceInfo(),
      expectNullArguments: true,
      response: FakePayloads.deviceInfo,
      verify: (v) => expect((v! as OnyxDeviceInfo).model, 'Tab Ultra C'),
    ),
    _Case(
      'device.getStorageInfo',
      'device.getStorageInfo',
      () => plugin.device.getStorageInfo(),
      expectNullArguments: true,
      response: FakePayloads.storageInfo,
      verify: (v) =>
          expect((v! as OnyxStorageInfo).storageRootPath, '/storage'),
    ),
    _Case(
      'device.getFirmwareInfo',
      'device.getFirmwareInfo',
      () => plugin.device.getFirmwareInfoJson(),
      expectNullArguments: true,
      response: '{"version":"1"}',
      verify: (v) => expect(v, '{"version":"1"}'),
    ),
    _Case(
      'device.getStatus',
      'device.getStatus',
      () => plugin.device.getStatus(),
      expectNullArguments: true,
      response: FakePayloads.deviceStatus,
      verify: (v) => expect((v! as OnyxDeviceStatus).serial, 'ABC123'),
    ),
    _Case(
      'device.getSystemProperty',
      'device.getSystemProperty',
      () => plugin.device.getSystemProperty('ro.product.model'),
      arguments: const {'key': 'ro.product.model'},
      response: 'Tab Ultra C',
      verify: (v) => expect(v, 'Tab Ultra C'),
    ),

    // epd（26）
    _Case(
      'epd.getRefreshMode',
      'epd.getRefreshMode',
      () => plugin.epd.getRefreshMode(),
      expectNullArguments: true,
      response: 'REGAL',
      verify: (v) => expect(v, OnyxRefreshMode.regal),
    ),
    _Case(
      'epd.setRefreshMode',
      'epd.setRefreshMode',
      () => plugin.epd.setRefreshMode(OnyxRefreshMode.fastX),
      arguments: const {'mode': 'FAST_X'},
    ),
    _Case(
      'epd.setGcInterval',
      'epd.setGcInterval',
      () => plugin.epd.setGcInterval(7),
      arguments: const {'interval': 7},
    ),
    _Case(
      'epd.partialRefresh',
      'epd.partialRefresh',
      () => plugin.epd.partialRefresh(regal: true),
      arguments: const {'regal': true},
    ),
    _Case(
      'epd.fullRefresh',
      'epd.fullRefresh',
      () => plugin.epd.fullRefresh(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.setAnimationMode',
      'epd.setAnimationMode',
      () => plugin.epd.setAnimationMode(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'epd.setAppUpdateMode',
      'epd.setAppUpdateMode',
      () => plugin.epd.setAppUpdateMode(OnyxAppUpdateMode.a2),
      arguments: const {'mode': 'A2'},
    ),
    _Case(
      'epd.setTransientUpdate',
      'epd.setTransientUpdate',
      () => plugin.epd.setTransientUpdate(false),
      arguments: const {'enabled': false},
    ),
    _Case(
      'epd.isHighContrastEnabled',
      'epd.isHighContrastEnabled',
      () => plugin.epd.isHighContrastEnabled(),
      expectNullArguments: true,
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'epd.setHighContrastEnabled',
      'epd.setHighContrastEnabled',
      () => plugin.epd.setHighContrastEnabled(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'epd.setDitherEnabled',
      'epd.setDitherEnabled',
      () => plugin.epd.setDitherEnabled(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'epd.setDisplayBrightness',
      'epd.setDisplayBrightness',
      () => plugin.epd.setDisplayBrightness(50),
      arguments: const {'value': 50},
    ),
    _Case(
      'epd.setDisplaySaturation',
      'epd.setDisplaySaturation',
      () => plugin.epd.setDisplaySaturation(40),
      arguments: const {'value': 40},
    ),
    _Case(
      'epd.enableNightModeAndClear',
      'epd.enableNightModeAndClear',
      () => plugin.epd.enableNightModeAndClear(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.setUpRegalPlus',
      'epd.setUpRegalPlus',
      () => plugin.epd.setUpRegalPlus(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.getStatus',
      'epd.getStatus',
      () => plugin.epd.getStatus(),
      expectNullArguments: true,
      response: FakePayloads.epdStatus,
      verify: (v) => expect((v! as OnyxEpdStatus).supportRegal, true),
    ),
    _Case(
      'epd.setFeature',
      'epd.setFeature',
      () => plugin.epd.setFeature(OnyxEpdFeature.ctpPower, enabled: false),
      arguments: const {'feature': 'CTP_POWER', 'enabled': false},
    ),
    _Case(
      'epd.applyDisplayTuning',
      'epd.applyDisplayTuning',
      () => plugin.epd.applyDisplayTuning(
        colorFilter: 1,
        monoLevel: 2,
        gammaEnabled: true,
        gammaValue: 3,
      ),
      arguments: const {
        'colorFilter': 1,
        'monoLevel': 2,
        'gammaEnabled': true,
        'gammaValue': 3,
      },
    ),
    _Case(
      'epd.applyDisplayTuning omits null options',
      'epd.applyDisplayTuning',
      () => plugin.epd.applyDisplayTuning(),
      arguments: const <String, Object?>{},
    ),
    _Case(
      'epd.refreshWithMode',
      'epd.refreshWithMode',
      () => plugin.epd.refreshWithMode(OnyxUpdateMode.regalPlus),
      arguments: const {'mode': 'REGAL_PLUS'},
    ),
    _Case(
      'epd.applyGCOnce',
      'epd.applyGCOnce',
      () => plugin.epd.applyGCOnce(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.waitForUpdateFinished',
      'epd.waitForUpdateFinished',
      () => plugin.epd.waitForUpdateFinished(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.holdDisplay',
      'epd.holdDisplay',
      () => plugin.epd.holdDisplay(
        hold: true,
        mode: OnyxUpdateMode.du,
        durationMs: 250,
      ),
      arguments: const {'hold': true, 'mode': 'DU', 'durationMs': 250},
    ),
    _Case(
      'epd.setViewUpdateMode null omits mode',
      'epd.setViewUpdateMode',
      () => plugin.epd.setViewUpdateMode(null),
      arguments: const <String, Object?>{},
    ),
    _Case(
      'epd.getScreenMetrics',
      'epd.getScreenMetrics',
      () => plugin.epd.getScreenMetrics(),
      expectNullArguments: true,
      response: FakePayloads.screenMetrics,
      verify: (v) => expect((v! as OnyxScreenMetrics).rawTouchMatrix.length, 9),
    ),
    _Case(
      'epd.getGlobalContrast',
      'epd.getGlobalContrast',
      () => plugin.epd.getGlobalContrast(),
      expectNullArguments: true,
      response: FakePayloads.globalContrast,
      verify: (v) => expect((v! as OnyxGlobalContrast).maxLevel, 10),
    ),
    _Case(
      'epd.setGlobalContrast',
      'epd.setGlobalContrast',
      () => plugin.epd.setGlobalContrast(6),
      arguments: const {'level': 6},
      response: true,
      verify: (v) => expect(v, true),
    ),

    // frontLight（9）
    _Case(
      'frontLight.getState',
      'frontLight.getState',
      () => plugin.frontLight.getState(),
      expectNullArguments: true,
      response: FakePayloads.frontLightState,
      verify: (v) => expect(
        (v! as OnyxFrontLightState).type,
        OnyxBrightnessType.warmAndCold,
      ),
    ),
    _Case(
      'frontLight.setValue',
      'frontLight.setValue',
      () => plugin.frontLight.setValue(OnyxLightChannel.warm, 30),
      arguments: const {'channel': 'WARM', 'value': 30},
    ),
    _Case(
      'frontLight.toggle',
      'frontLight.toggle',
      () => plugin.frontLight.toggle(OnyxLightChannel.cold),
      arguments: const {'channel': 'COLD'},
    ),
    _Case(
      'frontLight.showPanel',
      'frontLight.showPanel',
      () => plugin.frontLight.showSystemPanel(),
      expectNullArguments: true,
    ),
    _Case(
      'frontLight.canWriteSettings',
      'frontLight.canWriteSettings',
      () => plugin.frontLight.canWriteSystemSettings(),
      expectNullArguments: true,
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'frontLight.openWriteSettingsPermission',
      'frontLight.openWriteSettingsPermission',
      () => plugin.frontLight.openWriteSettingsPermission(),
      expectNullArguments: true,
    ),
    _Case(
      'frontLight.getChannelDetail',
      'frontLight.getChannelDetail',
      () => plugin.frontLight.getChannelDetail(OnyxLightChannel.frontLight),
      arguments: const {'channel': 'FL'},
      response: FakePayloads.lightChannelDetail,
      verify: (v) =>
          expect((v! as OnyxLightChannelDetail).values, <int>[0, 21, 42]),
    ),
    _Case(
      'frontLight.setChannelValue',
      'frontLight.setChannelValue',
      () => plugin.frontLight.setChannelValue(OnyxLightChannel.warm, 55),
      arguments: const {'channel': 'WARM', 'value': 55},
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'frontLight.setChannelPower',
      'frontLight.setChannelPower',
      () => plugin.frontLight.setChannelPower(OnyxLightChannel.cold, on: false),
      arguments: const {'channel': 'COLD', 'on': false},
      response: false,
      verify: (v) => expect(v, false),
    ),

    // system（15）
    _Case(
      'system.isFullScreen',
      'system.isFullScreen',
      () => plugin.system.isFullScreen(),
      expectNullArguments: true,
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'system.setFullScreen',
      'system.setFullScreen',
      () => plugin.system.setFullScreen(false),
      arguments: const {'enabled': false},
    ),
    _Case(
      'system.openSetting',
      'system.openSetting',
      () => plugin.system.openSetting(OnyxSettingPage.dateTime),
      arguments: const {'page': 'DATE_TIME'},
    ),
    _Case(
      'system.openModule with path and noteRoute',
      'system.openModule',
      () => plugin.system.openModule(
        OnyxSystemModule.note,
        path: '/sdcard/notes',
        noteRoute: OnyxNoteRoute.search,
      ),
      arguments: const {
        'module': 'OPEN_NOTE',
        'path': '/sdcard/notes',
        'noteRoute': 'SEARCH',
      },
    ),
    _Case(
      'system.openModule omits optional args',
      'system.openModule',
      () => plugin.system.openModule(OnyxSystemModule.library),
      arguments: const {'module': 'OPEN_HOME'},
    ),
    _Case(
      'system.getRotation',
      'system.getRotation',
      () => plugin.system.getRotation(),
      expectNullArguments: true,
      response: 90,
      verify: (v) => expect(v, 90),
    ),
    _Case(
      'system.setRotation',
      'system.setRotation',
      () => plugin.system.setRotation(180, affectSystem: true),
      arguments: const {'degrees': 180, 'affectSystem': true},
    ),
    _Case(
      'system.setAppOptimize',
      'system.setAppOptimize',
      () => plugin.system.setAppOptimize(
        packageName: 'com.example.app',
        fullScreen: true,
      ),
      arguments: const {'packageName': 'com.example.app', 'fullScreen': true},
    ),
    _Case(
      'system.setThreePointGestureEnabled',
      'system.setThreePointGestureEnabled',
      () => plugin.system.setThreePointGestureEnabled(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'system.sendNoteSplitScreenState',
      'system.sendNoteSplitScreenState',
      () => plugin.system.sendNoteSplitScreenState(false),
      arguments: const {'enabled': false},
    ),
    _Case(
      'system.sendRefreshLibraryBroadcast',
      'system.sendRefreshLibraryBroadcast',
      () => plugin.system.sendRefreshLibraryBroadcast(
        force: true,
        path: '/books',
      ),
      arguments: const {'force': true, 'path': '/books'},
    ),
    _Case(
      'system.sendRefreshLibraryBroadcast omits path',
      'system.sendRefreshLibraryBroadcast',
      () => plugin.system.sendRefreshLibraryBroadcast(),
      arguments: const {'force': false},
    ),
    _Case(
      'system.requestNoteKcbData',
      'system.requestNoteKcbData',
      () => plugin.system.requestNoteKcbData(),
      expectNullArguments: true,
    ),
    _Case(
      'system.getDisplayRotation',
      'system.getDisplayRotation',
      () => plugin.system.getDisplayRotation(),
      expectNullArguments: true,
      response: 1,
      verify: (v) => expect(v, 1),
    ),
    _Case(
      'system.setStatusBarEnabled',
      'system.setStatusBarEnabled',
      () => plugin.system.setStatusBarEnabled(false),
      arguments: const {'enabled': false},
    ),
    _Case(
      'system.showVolumePanel',
      'system.showVolumePanel',
      () => plugin.system.showVolumePanel(),
      expectNullArguments: true,
    ),
    _Case(
      'system.followSystemRotation',
      'system.followSystemRotation',
      () => plugin.system.followSystemRotation(270),
      arguments: const {'degrees': 270},
    ),

    // dictionary / screenResource / reader（6）
    _Case(
      'dictionary.query trims keyword',
      'dictionary.query',
      () => plugin.dictionary.query('  hello  '),
      arguments: const {'keyword': 'hello'},
      response: FakePayloads.dictionaryResult,
      verify: (v) =>
          expect((v! as OnyxDictionaryResult).entries.single.keyword, 'hello'),
    ),
    _Case(
      'screenResource.setImage',
      'screenResource.setImage',
      () => plugin.screenResource.setImage(
        OnyxScreenResource.wallpaper,
        '/p.png',
      ),
      arguments: const {'resource': 'WALLPAPER', 'filePath': '/p.png'},
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'screenResource.checkFileValid',
      'screenResource.checkFileValid',
      () => plugin.screenResource.checkImageFile('/p.png'),
      arguments: const {'filePath': '/p.png'},
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'reader.openBook',
      'reader.openBook',
      () => plugin.reader.openBook('/book.pdf'),
      arguments: const {'filePath': '/book.pdf'},
    ),
    _Case(
      'reader.queryProgress',
      'reader.queryProgress',
      () => plugin.reader.queryProgress('/book.pdf'),
      arguments: const {'filePath': '/book.pdf'},
      response: '0.5',
      verify: (v) => expect(v, '0.5'),
    ),
    _Case(
      'reader.restartProcess',
      'reader.restartProcess',
      () => plugin.reader.restartReaderProcess(),
      expectNullArguments: true,
    ),

    // eac（5）
    _Case(
      'eac.getStatus',
      'eac.getStatus',
      () => plugin.eac.getStatus(),
      expectNullArguments: true,
      response: FakePayloads.eacStatus,
      verify: (v) => expect((v! as OnyxEacStatus).enabled, true),
    ),
    _Case(
      'eac.setSupported',
      'eac.setSupported',
      () => plugin.eac.setSupported(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'eac.setEnabled',
      'eac.setEnabled',
      () => plugin.eac.setEnabled(false),
      arguments: const {'enabled': false},
    ),
    _Case(
      'eac.setRefreshConfigEnabled',
      'eac.setRefreshConfigEnabled',
      () => plugin.eac.setRefreshConfigEnabled(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'eac.setFollowSystemRotation',
      'eac.setFollowSystemRotation',
      () => plugin.eac.setFollowSystemRotation(false),
      arguments: const {'enabled': false},
    ),

    // power（5）
    _Case(
      'power.acquireWakeLock',
      'power.acquireWakeLock',
      () => plugin.power.acquireWakeLock('task', durationMs: 5000),
      arguments: const {'tag': 'task', 'durationMs': 5000},
    ),
    _Case(
      'power.acquireWakeLock omits duration',
      'power.acquireWakeLock',
      () => plugin.power.acquireWakeLock('task'),
      arguments: const {'tag': 'task'},
    ),
    _Case(
      'power.releaseWakeLock',
      'power.releaseWakeLock',
      () => plugin.power.releaseWakeLock(),
      expectNullArguments: true,
    ),
    _Case(
      'power.isWakeLockHeld',
      'power.isWakeLockHeld',
      () => plugin.power.isWakeLockHeld(),
      expectNullArguments: true,
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'power.acquireInfiniteWakeLock',
      'power.acquireInfiniteWakeLock',
      () => plugin.power.acquireInfiniteWakeLock(),
      expectNullArguments: true,
    ),
    _Case(
      'power.forceReleaseWakeLock',
      'power.forceReleaseWakeLock',
      () => plugin.power.forceReleaseWakeLock(),
      expectNullArguments: true,
    ),

    // device: newly added methods
    _Case(
      'device.getHardwareStatus',
      'device.getHardwareStatus',
      () => plugin.device.getHardwareStatus(),
      expectNullArguments: true,
      response: FakePayloads.hardwareStatus,
      verify: (v) =>
          expect((v! as OnyxHardwareStatus).activePenBatteryLevel, 77),
    ),
    _Case(
      'device.getEnvironmentPaths',
      'device.getEnvironmentPaths',
      () => plugin.device.getEnvironmentPaths(),
      expectNullArguments: true,
      response: FakePayloads.environmentPaths,
      verify: (v) =>
          expect((v! as OnyxEnvironmentPaths).books, '/sdcard/Books'),
    ),
    _Case(
      'device.getNetworkStatus',
      'device.getNetworkStatus',
      () => plugin.device.getNetworkStatus(),
      expectNullArguments: true,
      response: FakePayloads.networkStatus,
      verify: (v) => expect((v! as OnyxNetworkStatus).linkSpeedMbps, 72),
    ),
    _Case(
      'device.setWifiEnabled',
      'device.setWifiEnabled',
      () => plugin.device.setWifiEnabled(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'device.toggleWifi',
      'device.toggleWifi',
      () => plugin.device.toggleWifi(),
      expectNullArguments: true,
    ),
    _Case(
      'device.setLowWorkTimeout',
      'device.setLowWorkTimeout',
      () => plugin.device.setLowWorkTimeout(OnyxLowWorkType.wifi, 30000),
      arguments: const {'type': 'WIFI', 'timeoutMs': 30000},
    ),
    _Case(
      'device.setStandbyByPowerButton',
      'device.setStandbyByPowerButton',
      () => plugin.device.setStandbyByPowerButton(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'device.getSystemConfig',
      'device.getSystemConfig',
      () => plugin.device.getSystemConfig('key'),
      arguments: const {'key': 'key'},
      response: 'value',
      verify: (v) => expect(v, 'value'),
    ),
    _Case(
      'device.setSystemConfig',
      'device.setSystemConfig',
      () => plugin.device.setSystemConfig('key', 'value'),
      arguments: const {'key': 'key', 'value': 'value'},
    ),
    _Case(
      'device.setPowerOffTimeout',
      'device.setPowerOffTimeout',
      () => plugin.device.setPowerOffTimeout(30),
      arguments: const {'seconds': 30},
    ),
    _Case(
      'device.setStandbyTimeout',
      'device.setStandbyTimeout',
      () => plugin.device.setStandbyTimeout(15),
      arguments: const {'seconds': 15},
    ),
    _Case(
      'device.goToSleep',
      'device.goToSleep',
      () => plugin.device.goToSleep(),
      expectNullArguments: true,
    ),
    _Case(
      'device.checkFirmwareUpdate',
      'device.checkFirmwareUpdate',
      () => plugin.device.checkFirmwareUpdate(),
      expectNullArguments: true,
      response: FakePayloads.firmwareUpdate,
      verify: (v) => expect((v! as OnyxFirmwareUpdateInfo).valid, true),
    ),

    // epd: newly added methods
    _Case(
      'epd.getSystemUpdateMode',
      'epd.getSystemUpdateMode',
      () => plugin.epd.getSystemUpdateMode(),
      expectNullArguments: true,
      response: 'GC',
      verify: (v) => expect(v, OnyxUpdateMode.gc),
    ),
    _Case(
      'epd.setSystemUpdateMode',
      'epd.setSystemUpdateMode',
      () => plugin.epd.setSystemUpdateMode(OnyxUpdateMode.gc),
      arguments: const {'mode': 'GC'},
    ),
    _Case(
      'epd.getAppRefreshMode',
      'epd.getAppRefreshMode',
      () => plugin.epd.getAppRefreshMode(),
      expectNullArguments: true,
      response: 'REGAL',
      verify: (v) => expect(v, OnyxUpdateOption.regal),
    ),
    _Case(
      'epd.setAppRefreshMode',
      'epd.setAppRefreshMode',
      () => plugin.epd.setAppRefreshMode(OnyxUpdateOption.regal),
      arguments: const {'option': 'REGAL'},
    ),
    _Case(
      'epd.setDisplayScheme',
      'epd.setDisplayScheme',
      () => plugin.epd.setDisplayScheme(1),
      arguments: const {'scheme': 1},
    ),
    _Case(
      'epd.isDeepGcMode',
      'epd.isDeepGcMode',
      () => plugin.epd.isDeepGcMode(),
      expectNullArguments: true,
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'epd.useFastScheme',
      'epd.useFastScheme',
      () => plugin.epd.useFastScheme(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.setTrigger',
      'epd.setTrigger',
      () => plugin.epd.setTrigger(2),
      arguments: const {'trigger': 2},
    ),
    _Case(
      'epd.setEpdTurbo',
      'epd.setEpdTurbo',
      () => plugin.epd.setEpdTurbo(3),
      arguments: const {'level': 3},
    ),
    _Case(
      'epd.useGCForNewSurface',
      'epd.useGCForNewSurface',
      () => plugin.epd.useGCForNewSurface(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'epd.setAutoSyncBufEnable',
      'epd.setAutoSyncBufEnable',
      () => plugin.epd.setAutoSyncBufEnable(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'epd.fillWhiteOnWakeup',
      'epd.fillWhiteOnWakeup',
      () => plugin.epd.fillWhiteOnWakeup(true),
      arguments: const {'enabled': true, 'mode': 'GC'},
    ),
    _Case(
      'epd.resetEpd',
      'epd.resetEpd',
      () => plugin.epd.resetEpd(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.gcRefresh',
      'epd.gcRefresh',
      () => plugin.epd.gcRefresh(),
      arguments: const {'regal': false},
    ),
    _Case(
      'epd.byPass',
      'epd.byPass',
      () => plugin.epd.byPass(1),
      arguments: const {'value': 1},
    ),
    _Case(
      'epd.resetEpdPost',
      'epd.resetEpdPost',
      () => plugin.epd.resetEpdPost(),
      expectNullArguments: true,
    ),
    _Case(
      'epd.setPainterStyle',
      'epd.setPainterStyle',
      () => plugin.epd.setPainterStyle(true),
      arguments: const {'enabled': true},
    ),
    _Case(
      'epd.setCtpDisableRegion',
      'epd.setCtpDisableRegion',
      () => plugin.epd.setCtpDisableRegion(const [OnyxRect(1, 2, 3, 4)]),
      arguments: const {
        'scope': 'APP',
        'rects': [
          <String, Object?>{
            'left': 1.0,
            'top': 2.0,
            'right': 3.0,
            'bottom': 4.0,
          },
        ],
        'excludeRects': <Object?>[],
      },
    ),
    _Case(
      'epd.resetCtpDisableRegion',
      'epd.resetCtpDisableRegion',
      () => plugin.epd.resetCtpDisableRegion(),
      arguments: const {'scope': 'APP'},
    ),
    _Case(
      'epd.setHandwritingRegionLimit',
      'epd.setHandwritingRegionLimit',
      () => plugin.epd.setHandwritingRegionLimit(const [OnyxRect(1, 2, 3, 4)]),
      arguments: const {
        'rects': [
          <String, Object?>{
            'left': 1.0,
            'top': 2.0,
            'right': 3.0,
            'bottom': 4.0,
          },
        ],
      },
    ),
    _Case(
      'epd.setHandwritingRegionMode',
      'epd.setHandwritingRegionMode',
      () => plugin.epd.setHandwritingRegionMode(1),
      arguments: const {'mode': 1},
    ),
    _Case(
      'epd.setHandwritingRegionExclude',
      'epd.setHandwritingRegionExclude',
      () =>
          plugin.epd.setHandwritingRegionExclude(const [OnyxRect(1, 2, 3, 4)]),
      arguments: const {
        'rects': [
          <String, Object?>{
            'left': 1.0,
            'top': 2.0,
            'right': 3.0,
            'bottom': 4.0,
          },
        ],
      },
    ),
    _Case(
      'epd.handwritingRepaint',
      'epd.handwritingRepaint',
      () => plugin.epd.handwritingRepaint(const OnyxRect(1, 2, 3, 4)),
      arguments: const {
        'rect': <String, Object?>{
          'left': 1.0,
          'top': 2.0,
          'right': 3.0,
          'bottom': 4.0,
        },
      },
    ),
    _Case(
      'epd.setUpdListSize',
      'epd.setUpdListSize',
      () => plugin.epd.setUpdListSize(8),
      arguments: const {'size': 8},
    ),
    _Case(
      'epd.resetUpdListSize',
      'epd.resetUpdListSize',
      () => plugin.epd.resetUpdListSize(),
      expectNullArguments: true,
    ),

    // frontLight: newly added methods
    _Case(
      'frontLight.getDetail',
      'frontLight.getDetail',
      () => plugin.frontLight.getDetail(),
      expectNullArguments: true,
      response: FakePayloads.frontLightDetail,
      verify: (v) =>
          expect((v! as OnyxFrontLightDetail).brightnessMaximum, 100),
    ),
    _Case(
      'frontLight.setNaturalBrightness',
      'frontLight.setNaturalBrightness',
      () => plugin.frontLight.setNaturalBrightness(5),
      arguments: const {'value': 5},
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'frontLight.adjustBrightness',
      'frontLight.adjustBrightness',
      () => plugin.frontLight.adjustBrightness(-1),
      arguments: const {'delta': -1},
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'frontLight.setWarmLightDeviceValue',
      'frontLight.setWarmLightDeviceValue',
      () => plugin.frontLight.setWarmLightDeviceValue(5),
      arguments: const {'value': 5},
    ),
    _Case(
      'frontLight.setColdLightDeviceValue',
      'frontLight.setColdLightDeviceValue',
      () => plugin.frontLight.setColdLightDeviceValue(6),
      arguments: const {'value': 6},
    ),
    _Case(
      'frontLight.setWarmLightPower',
      'frontLight.setWarmLightPower',
      () => plugin.frontLight.setWarmLightPower(true),
      arguments: const {'on': true},
    ),
    _Case(
      'frontLight.setColdLightPower',
      'frontLight.setColdLightPower',
      () => plugin.frontLight.setColdLightPower(false),
      arguments: const {'on': false},
    ),
    _Case(
      'frontLight.turnOn',
      'frontLight.turnOn',
      () => plugin.frontLight.turnOn(),
      expectNullArguments: true,
    ),
    _Case(
      'frontLight.turnOff',
      'frontLight.turnOff',
      () => plugin.frontLight.turnOff(),
      expectNullArguments: true,
    ),

    // screenResource / system: newly added methods
    _Case(
      'screenResource.getScreenSaverConfig',
      'screenResource.getScreenSaverConfig',
      () => plugin.screenResource.getScreenSaverConfig(),
      expectNullArguments: true,
      response: FakePayloads.screenSaverConfig,
      verify: (v) => expect((v! as OnyxScreenSaverConfig).name, 'demo'),
    ),
    _Case(
      'screenResource.setAllScreenSaver',
      'screenResource.setAllScreenSaver',
      () => plugin.screenResource.setAllScreenSaver(
        name: 'demo',
        targetFormat: 'png',
        targetDir: '/sdcard/screensaver',
        initialNumber: 1,
        picRotateDegrees: 90,
      ),
      arguments: const {
        'name': 'demo',
        'targetFormat': 'png',
        'targetDir': '/sdcard/screensaver',
        'initialNumber': 1,
        'picRotateDegrees': 90,
      },
    ),
    _Case(
      'system.getInversion',
      'system.getInversion',
      () => plugin.system.getInversion(),
      expectNullArguments: true,
      response: true,
      verify: (v) => expect(v, true),
    ),
    _Case(
      'system.setInversion',
      'system.setInversion',
      () => plugin.system.setInversion(true),
      arguments: const {'enabled': true},
    ),
  ];

  group('main channel contract (${cases.length} calls)', () {
    for (final c in cases) {
      test(c.name, () async {
        platform.responses[c.channelMethod] = c.response;
        final value = await c.invoke();
        expect(platform.only.method, c.channelMethod);
        if (c.arguments != null) {
          expect(platform.only.arguments, c.arguments);
        } else if (c.expectNullArguments) {
          expect(platform.only.arguments, isNull);
        }
        c.verify?.call(value);
      });
    }
  });

  group('null result fallbacks', () {
    test('boolean / string / int / enum fallbacks', () async {
      expect(await plugin.epd.isHighContrastEnabled(), false);
      expect(await plugin.frontLight.canWriteSystemSettings(), false);
      expect(await plugin.system.isFullScreen(), false);
      expect(await plugin.system.getRotation(), 0);
      expect(await plugin.system.getDisplayRotation(), 0);
      expect(await plugin.power.isWakeLockHeld(), false);
      expect(await plugin.device.getFirmwareInfoJson(), isNull);
      expect(await plugin.device.getSystemProperty('k'), '');
      expect(await plugin.reader.queryProgress('/b'), '');
      expect(
        await plugin.screenResource.setImage(
          OnyxScreenResource.screensaver,
          '/p',
        ),
        false,
      );
      expect(await plugin.screenResource.checkImageFile('/p'), false);
      expect(
        await plugin.frontLight.setChannelValue(OnyxLightChannel.warm, 1),
        false,
      );
      expect(
        await plugin.frontLight.setChannelPower(
          OnyxLightChannel.warm,
          on: true,
        ),
        false,
      );
      expect(await plugin.epd.setGlobalContrast(1), false);
      expect(await plugin.epd.getRefreshMode(), OnyxRefreshMode.normal);
      expect(await plugin.epd.isDeepGcMode(), false);
      expect(await plugin.system.getInversion(), false);
      expect(await plugin.frontLight.setNaturalBrightness(1), false);
    });

    test('platform errors propagate to callers', () async {
      platform.failures['epd.fullRefresh'] = PlatformException(
        code: 'onyx_sdk_error',
        message: 'boom',
      );
      await expectLater(
        plugin.epd.fullRefresh(),
        throwsA(isA<PlatformException>()),
      );
    });
  });

  group('argument validation', () {
    test('epd.setGcInterval rejects < 1', () {
      expect(() => plugin.epd.setGcInterval(0), throwsArgumentError);
    });
    test('frontLight.setValue rejects negative values', () {
      expect(
        () => plugin.frontLight.setValue(OnyxLightChannel.warm, -1),
        throwsArgumentError,
      );
    });
    test('system.setRotation rejects non-right angles', () {
      expect(() => plugin.system.setRotation(45), throwsArgumentError);
    });
    test('system.setAppOptimize rejects blank package', () {
      expect(
        () => plugin.system.setAppOptimize(packageName: ' ', fullScreen: true),
        throwsArgumentError,
      );
    });
    test('power.acquireWakeLock validates tag and duration', () {
      expect(() => plugin.power.acquireWakeLock(''), throwsArgumentError);
      expect(
        () => plugin.power.acquireWakeLock('tag', durationMs: 0),
        throwsArgumentError,
      );
    });
    test('new APIs reject invalid arguments', () {
      expect(() => plugin.epd.setEpdTurbo(-1), throwsArgumentError);
      expect(
        () => plugin.device.setLowWorkTimeout(OnyxLowWorkType.wifi, -1),
        throwsArgumentError,
      );
      expect(
        () => plugin.screenResource.setAllScreenSaver(
          name: ' ',
          targetFormat: 'png',
          targetDir: '/tmp',
          initialNumber: 1,
          picRotateDegrees: 0,
        ),
        throwsArgumentError,
      );
    });
    test('content APIs reject blank paths', () {
      expect(() => plugin.dictionary.query(' '), throwsArgumentError);
      expect(
        () =>
            plugin.screenResource.setImage(OnyxScreenResource.screensaver, ''),
        throwsArgumentError,
      );
      expect(() => plugin.reader.openBook(''), throwsArgumentError);
      expect(() => plugin.reader.queryProgress(''), throwsArgumentError);
    });
  });

  test('getPlatformVersion goes through the platform interface', () async {
    expect(await plugin.getPlatformVersion(), 'Android 13');
    expect(platform.only.method, 'getPlatformVersion');
  });
}
