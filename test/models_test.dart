import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

import 'helpers/fake_platform.dart';

void main() {
  group('all enum native names', () {
    final enums = <String, List<({Enum value, String name})>>{
      'OnyxRefreshMode': [
        for (final v in OnyxRefreshMode.values) (value: v, name: v.nativeName),
      ],
      'OnyxAppUpdateMode': [
        for (final v in OnyxAppUpdateMode.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxLightChannel': [
        for (final v in OnyxLightChannel.values) (value: v, name: v.nativeName),
      ],
      'OnyxScreenResource': [
        for (final v in OnyxScreenResource.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxSettingPage': [
        for (final v in OnyxSettingPage.values) (value: v, name: v.nativeName),
      ],
      'OnyxSystemModule': [
        for (final v in OnyxSystemModule.values) (value: v, name: v.nativeName),
      ],
      'OnyxNoteRoute': [
        for (final v in OnyxNoteRoute.values) (value: v, name: v.nativeName),
      ],
      'OnyxPenStyle': [
        for (final v in OnyxPenStyle.values) (value: v, name: v.nativeName),
      ],
      'OnyxPenFingerState': [
        for (final v in OnyxPenFingerState.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxPenRegionMode': [
        for (final v in OnyxPenRegionMode.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxStrokeFilterAlgorithm': [
        for (final v in OnyxStrokeFilterAlgorithm.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxManagedPenPhase': [
        for (final v in OnyxManagedPenPhase.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxEpdFeature': [
        for (final v in OnyxEpdFeature.values) (value: v, name: v.nativeName),
      ],
      'OnyxUpdateMode': [
        for (final v in OnyxUpdateMode.values) (value: v, name: v.nativeName),
      ],
      'OnyxPointMapping': [
        for (final v in OnyxPointMapping.values) (value: v, name: v.nativeName),
      ],
      'OnyxUpdateOption': [
        for (final v in OnyxUpdateOption.values) (value: v, name: v.nativeName),
      ],
      'OnyxCtpRegionScope': [
        for (final v in OnyxCtpRegionScope.values)
          (value: v, name: v.nativeName),
      ],
      'OnyxLowWorkType': [
        for (final v in OnyxLowWorkType.values) (value: v, name: v.nativeName),
      ],
    };

    const expected = <String, List<String>>{
      'OnyxRefreshMode': ['NORMAL', 'FAST_QUALITY', 'REGAL', 'FAST', 'FAST_X'],
      'OnyxAppUpdateMode': ['NORMAL', 'ANIMATION_X', 'A2', 'DU'],
      'OnyxLightChannel': [
        'FL',
        'WARM',
        'COLD',
        'CTM_BRIGHTNESS',
        'CTM_TEMPERATURE',
      ],
      'OnyxScreenResource': ['SCREENSAVER', 'SHUTDOWN', 'WALLPAPER'],
      'OnyxSettingPage': ['NETWORK', 'DATE_TIME'],
      'OnyxSystemModule': [
        'OPEN_HOME',
        'OPEN_SHOP',
        'OPEN_NOTE',
        'OPEN_STORAGE',
        'OPEN_APPS',
        'OPEN_SETTING',
        'OPEN_APPLICATION_MANAGEMENT',
        'OPEN_ACCOUNT_MANAGER',
      ],
      'OnyxNoteRoute': ['SEARCH', 'BACKUP', 'COMMON_SETTING', 'AI_SETTING'],
      'OnyxPenStyle': [
        'FOUNTAIN',
        'NEO_BRUSH',
        'PENCIL',
        'MARKER',
        'CHARCOAL',
        'CHARCOAL_V2',
        'DASH',
        'SQUARE_PEN',
      ],
      'OnyxPenFingerState': [
        'PEN_START',
        'PEN_DRAWING',
        'PEN_PAUSE',
        'PEN_STOP',
      ],
      'OnyxPenRegionMode': ['SINGLE', 'MULTI'],
      'OnyxStrokeFilterAlgorithm': ['RDP', 'UNIFORM'],
      'OnyxManagedPenPhase': ['DOWN', 'MOVE', 'UP'],
      'OnyxEpdFeature': [
        'REGAL',
        'NIGHT_MODE',
        'COLOR_ADJUST',
        'COLOR_CU',
        'SYSTEM_FAST_MODE',
        'CTP_POWER',
        'EMTP_POWER',
        'A2_FOR_VIEW',
        'SCRIBBLE_MODE',
        'SCREEN_HAND_WRITING',
      ],
      'OnyxUpdateMode': [
        'None',
        'DU',
        'DU4',
        'GU',
        'GU_FAST',
        'GC',
        'GCC',
        'DEEP_GC',
        'ANIMATION',
        'ANIMATION_QUALITY',
        'ANIMATION_MONO',
        'ANIMATION_X',
        'GC4',
        'REGAL',
        'REGAL_D',
        'REGAL_PLUS',
        'DU_QUALITY',
        'HAND_WRITING_REPAINT_MODE',
      ],
      'OnyxPointMapping': ['TO_VIEW', 'TO_EPD', 'TO_RAW_TOUCH'],
      'OnyxUpdateOption': ['NORMAL', 'FAST_QUALITY', 'REGAL', 'FAST', 'FAST_X'],
      'OnyxCtpRegionScope': ['APP', 'SYSTEM'],
      'OnyxLowWorkType': ['WIFI', 'BLUETOOTH', 'AUDIO'],
    };

    for (final entry in enums.entries) {
      test('${entry.key} values match the native contract', () {
        expect(entry.value.map((e) => e.name).toList(), expected[entry.key]);
      });
    }

    test('OnyxBrightnessType has all four states', () {
      expect(OnyxBrightnessType.values.length, 4);
    });
  });

  group('model parsing', () {
    test('OnyxCapabilities.fromMap / toSupportMap', () {
      final c = OnyxCapabilities.fromMap(FakePayloads.capabilities);
      expect(c.isOnyxDevice, true);
      expect(c.supportsEac, true);
      expect(c.isSettingsComponentAvailable, true);
      final support = c.toSupportMap();
      expect(support['onyxDevice'], true);
      expect(support['systemLauncher'], true);
      expect(support['settingsComponent'], true);
      expect(support.length, 12);
    });

    test('OnyxDeviceInfo.fromMap all fields', () {
      final info = OnyxDeviceInfo.fromMap(FakePayloads.deviceInfo);
      expect(info.manufacturer, 'ONYX');
      expect(info.brand, 'BOOX');
      expect(info.model, 'Tab Ultra C');
      expect(info.device, 'onyx');
      expect(info.product, 'onyx');
      expect(info.androidRelease, '13');
      expect(info.sdkInt, 33);
      expect(info.packageName, 'com.example.app');
    });

    test('OnyxStorageInfo.fromMap including SDK roots', () {
      final s = OnyxStorageInfo.fromMap(FakePayloads.storageInfo);
      expect(s.externalStoragePath, '/storage/emulated/0');
      expect(s.externalStorageState, 'mounted');
      expect(s.removableSdCardPath, '');
      expect(s.storageRootPath, '/storage');
      expect(s.sdkExternalStoragePath, '/storage/emulated/0');
      final empty = OnyxStorageInfo.fromMap(const <String, Object?>{});
      expect(empty.storageRootPath, '');
      expect(empty.sdkExternalStoragePath, '');
    });

    test('OnyxFrontLightState covers all brightness types', () {
      for (final entry in <String, OnyxBrightnessType>{
        'FL': OnyxBrightnessType.frontLight,
        'WARM_AND_COLD': OnyxBrightnessType.warmAndCold,
        'CTM': OnyxBrightnessType.ctm,
        'UNKNOWN': OnyxBrightnessType.none,
      }.entries) {
        final state = OnyxFrontLightState.fromMap(<String, Object?>{
          'type': entry.key,
          'channels': <Object?>[],
        });
        expect(state.type, entry.value, reason: entry.key);
      }
      final state = OnyxFrontLightState.fromMap(FakePayloads.frontLightState);
      expect(state.channels.single.channel, OnyxLightChannel.warm);
      expect(state.channels.single.value, 12);
      expect(state.channels.single.max, 100);
      expect(state.channels.single.isOn, true);
    });

    test('OnyxLightValue.fromMap rejects unknown channels', () {
      expect(
        () => OnyxLightValue.fromMap(const <String, Object?>{
          'channel': 'NOT_A_CHANNEL',
          'value': 1,
          'max': 2,
          'isOn': true,
        }),
        throwsStateError,
      );
    });

    test('OnyxDictionaryResult.fromMap nested entries', () {
      final r = OnyxDictionaryResult.fromMap(FakePayloads.dictionaryResult);
      expect(r.state, 1);
      expect(r.entries.single.dictionaryName, 'demo');
      expect(r.entries.single.keyword, 'hello');
      expect(r.entries.single.explanation, 'greeting');
      expect(r.entries.single.state, 1);
    });

    test('OnyxEacStatus.fromMap all fields', () {
      final s = OnyxEacStatus.fromMap(FakePayloads.eacStatus);
      expect(s.supported, true);
      expect(s.enabled, true);
      expect(s.hookEpdc, false);
      expect(s.refreshConfigEnabled, true);
      expect(s.followSystemRotation, false);
    });

    test('OnyxPenPoint.fromMap / toMap roundtrip', () {
      final p = OnyxPenPoint.fromMap(const <String, Object?>{
        'x': 1,
        'y': 2,
        'pressure': 0.5,
        'size': 0.25,
        'timestamp': 99,
      });
      expect(p.x, 1.0);
      expect(p.y, 2.0);
      expect(p.pressure, 0.5);
      expect(p.size, 0.25);
      expect(p.timestamp, 99);
      expect(p.toMap(), <String, Object?>{
        'x': 1.0,
        'y': 2.0,
        'pressure': 0.5,
        'size': 0.25,
        'timestamp': 99,
      });
    });

    test('OnyxPenStroke.fromMap parses eraser strokes', () {
      final s = OnyxPenStroke.fromMap(const <String, Object?>{
        'isEraser': true,
        'points': <Object?>[
          <String, Object?>{
            'x': 3,
            'y': 4,
            'pressure': 1,
            'size': 1,
            'timestamp': 7,
          },
        ],
      });
      expect(s.isEraser, true);
      expect(s.points.single.x, 3.0);
      expect(s.points.single.timestamp, 7);
    });

    test('OnyxStrokeFilterResult.fromMap', () {
      final r = OnyxStrokeFilterResult.fromMap(const <String, Object?>{
        'points': <Object?>[
          <String, Object?>{
            'x': 1,
            'y': 2,
            'pressure': 1,
            'size': 1,
            'timestamp': 3,
          },
        ],
        'originalCount': 10,
        'filteredCount': 1,
      });
      expect(r.originalCount, 10);
      expect(r.filteredCount, 1);
      expect(r.points.single.x, 1.0);
    });

    test('OnyxRect / OnyxStrokeRegionConfig.toMap full payload', () {
      expect(const OnyxRect(1, 2, 3, 4).toMap(), <String, Object?>{
        'left': 1.0,
        'top': 2.0,
        'right': 3.0,
        'bottom': 4.0,
      });
      final config = const OnyxStrokeRegionConfig(
        strokeStyle: 5,
        strokeWidth: 4,
        strokeColor: 0xFF123456,
        eraserEnabled: true,
        eraserPainter: 2,
        penButton: 'BTN',
        params: <double>[1, 2, 3],
      ).toMap();
      expect(config['strokeStyle'], 5);
      expect(config['strokeWidth'], 4.0);
      expect(config['strokeColor'], 0xFF123456);
      expect(config['eraserEnabled'], true);
      expect(config['eraserPainter'], 2);
      expect(config['penButton'], 'BTN');
      expect(config['params'], <double>[1, 2, 3]);
    });

    test('OnyxEpdStatus / OnyxScreenMetrics / OnyxGlobalContrast', () {
      final epd = OnyxEpdStatus.fromMap(FakePayloads.epdStatus);
      expect(epd.supportRegal, true);
      expect(epd.regalEnabled, true);
      expect(epd.usingRegal, false);
      expect(epd.nightModeSupported, true);
      expect(epd.inFastMode, false);
      expect(epd.inSystemFastMode, false);
      expect(epd.ctpPowerOn, true);
      expect(epd.emtpPowerOn, false);
      expect(epd.gcInterval, 5);
      final m = OnyxScreenMetrics.fromMap(FakePayloads.screenMetrics);
      expect(m.epdWidth, 1404.0);
      expect(m.touchHeight, 1872.0);
      expect(m.rawTouchMatrix, <double>[1, 0, 0, 0, 1, 0, 0, 0, 1]);
      final c = OnyxGlobalContrast.fromMap(FakePayloads.globalContrast);
      expect(c.level, 4);
      expect(c.maxLevel, 10);
      expect(c.highContrastEnabled, false);
    });

    test('OnyxLightChannelDetail / OnyxDeviceStatus / OnyxPenState', () {
      final d = OnyxLightChannelDetail.fromMap(FakePayloads.lightChannelDetail);
      expect(d.type, 1);
      expect(d.value, 42);
      expect(d.values, <int>[0, 21, 42]);
      expect(d.index, 2);
      expect(d.maxIndex, 2);
      expect(d.isOn, true);
      final s = OnyxDeviceStatus.fromMap(FakePayloads.deviceStatus);
      expect(s.serial, 'ABC123');
      expect(s.cpuId, 'cpu');
      expect(s.uniqueId, 'uid');
      expect(s.applicationName, 'demo');
      expect(s.applicationFingerprint, 'fp');
      expect(s.batteryPercent, 80);
      expect(s.densityDpi, 320.0);
      expect(s.statusBarHeight, 24);
      expect(s.isInteractive, true);
      expect(s.isLandscape, false);
      expect(s.autoRotationEnabled, true);
      expect(s.multiWindow, false);
      expect(s.fingerprintSupported, true);
      expect(OnyxDeviceStatus.fromMap(const <String, Object?>{}).serial, '');
      final p = OnyxPenState.fromMap(const <String, Object?>{
        'created': true,
        'inputEnabled': false,
        'renderEnabled': true,
      });
      expect(p.created, true);
      expect(p.inputEnabled, false);
      expect(p.renderEnabled, true);
    });

    test('OnyxPenOptions.toMap includes only provided fields', () {
      const all = OnyxPenOptions(
        brushRawDrawingEnabled: true,
        eraserRawDrawingEnabled: false,
        eraserPainter: 3,
        sideBtnErase: true,
        filterRepeatMovePoint: false,
        postInputEvent: true,
        touchListenerEnabled: false,
        hostViewScrollListenerEnabled: true,
        penDebugEnabled: false,
        rawInputReaderEnabled: true,
        fingerTouchPressureEnabled: false,
        fingerTouchPressure: 0.75,
        onlyFingerTouch: true,
      );
      expect(all.toMap(), <String, Object?>{
        'brushRawDrawingEnabled': true,
        'eraserRawDrawingEnabled': false,
        'eraserPainter': 3,
        'sideBtnErase': true,
        'filterRepeatMovePoint': false,
        'postInputEvent': true,
        'touchListenerEnabled': false,
        'hostViewScrollListenerEnabled': true,
        'penDebugEnabled': false,
        'rawInputReaderEnabled': true,
        'fingerTouchPressureEnabled': false,
        'fingerTouchPressure': 0.75,
        'onlyFingerTouch': true,
      });
      expect(const OnyxPenOptions().toMap(), isEmpty);
    });

    test('new hardware/network/frontLight models parse all fields', () {
      final hardware = OnyxHardwareStatus.fromMap(FakePayloads.hardwareStatus);
      expect(hardware.activePenMacAddress, 'AA:BB');
      expect(hardware.wirelessCharging, true);
      expect(hardware.standbyTimeout, 15);

      final network = OnyxNetworkStatus.fromMap(FakePayloads.networkStatus);
      expect(network.ssid, 'demo');
      expect(network.signalLevel, 3);
      expect(network.mobileDataEnabled, false);

      final frontLight = OnyxFrontLightDetail.fromMap(
        FakePayloads.frontLightDetail,
      );
      expect(frontLight.brightness, 50);
      expect(frontLight.warmValues, <int>[1, 2]);
      expect(frontLight.valueList, <int>[0, 10, 20]);

      final paths = OnyxEnvironmentPaths.fromMap(FakePayloads.environmentPaths);
      expect(paths.removableSdCard, '/storage/sdcard1');
      expect(paths.download, '/sdcard/Download');
    });

    test('screen saver and firmware models parse all fields', () {
      final config = OnyxScreenSaverConfig.fromMap(
        FakePayloads.screenSaverConfig,
      );
      expect(config.targetFormat, 'png');
      expect(config.picRotateDegrees, 90);
      expect(config.convertToGrayScale, true);
      expect(config.fullScreenPhysicalWidth, 1404);

      final firmware = OnyxFirmwareUpdateInfo.fromMap(
        FakePayloads.firmwareUpdate,
      );
      expect(firmware.available, true);
      expect(firmware.url, 'https://example.com/fw.zip');
      expect(firmware.changeLog, ' fixes');
    });
  });

  group('payload helpers', () {
    test('onyxMap normalises keys and rejects non-maps', () {
      expect(onyxMap(<Object?, Object?>{1: 'a'}), <String, Object?>{'1': 'a'});
      expect(() => onyxMap('bad'), throwsStateError);
      expect(() => onyxMap(null), throwsStateError);
    });

    test('onyxList accepts null and rejects non-lists', () {
      expect(onyxList(null), isEmpty);
      expect(onyxList(<Object?>[1, 2]), <Object?>[1, 2]);
      expect(() => onyxList('bad'), throwsStateError);
    });

    test('Color.toARGB32 encodes the pen colour', () {
      expect(const Color(0xFF123456).toARGB32(), 0xFF123456);
    });

    test('models tolerate malformed numeric and list fields', () {
      expect(
        () =>
            OnyxDeviceInfo.fromMap(<String, Object?>{'sdkInt': 'not-a-number'}),
        throwsA(isA<TypeError>()),
      );
      final info = OnyxDeviceInfo.fromMap(<String, Object?>{
        'manufacturer': 42,
      });
      expect(info.manufacturer, '42');

      final state = OnyxFrontLightState.fromMap(<String, Object?>{
        'type': 'UNKNOWN',
        'channels': <Object?>[],
      });
      expect(state.type, OnyxBrightnessType.none);
      expect(state.channels, isEmpty);
      expect(
        () => OnyxFrontLightState.fromMap(<String, Object?>{
          'type': 'FL',
          'channels': <Object?>[null],
        }),
        throwsStateError,
      );
    });

    test('empty dictionary and stroke payloads parse safely', () {
      final result = OnyxDictionaryResult.fromMap(<String, Object?>{
        'state': 0,
        'entries': <Object?>[],
      });
      expect(result.entries, isEmpty);
      final stroke = OnyxPenStroke.fromMap(<String, Object?>{
        'isEraser': false,
        'points': <Object?>[],
      });
      expect(stroke.points, isEmpty);
    });

    test('oversized and negative numeric payloads do not overflow', () {
      final status = OnyxEpdStatus.fromMap(<String, Object?>{
        'gcInterval': -5,
        'epdWidth': -1.0,
      });
      expect(status.gcInterval, -5);
      final metrics = OnyxScreenMetrics.fromMap(<String, Object?>{
        'epdWidth': 1e30,
        'rawTouchMatrix': <Object?>[],
      });
      expect(metrics.rawTouchMatrix, isEmpty);
      expect(metrics.epdWidth, 1e30);
    });
  });
}
