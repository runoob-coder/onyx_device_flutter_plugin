enum OnyxRefreshMode {
  normal('NORMAL'),
  fastQuality('FAST_QUALITY'),
  regal('REGAL'),
  fast('FAST'),
  fastX('FAST_X');

  const OnyxRefreshMode(this.nativeName);
  final String nativeName;
}

enum OnyxAppUpdateMode {
  normal('NORMAL'),
  animationX('ANIMATION_X'),
  a2('A2'),
  du('DU');

  const OnyxAppUpdateMode(this.nativeName);
  final String nativeName;
}

/// SDK `UpdateOption`: app-level refresh policy, closer to firmware modes than [OnyxUpdateMode].
enum OnyxUpdateOption {
  normal('NORMAL'),
  fastQuality('FAST_QUALITY'),
  regal('REGAL'),
  fast('FAST'),
  fastX('FAST_X');

  const OnyxUpdateOption(this.nativeName);
  final String nativeName;
}

/// Scope of the CTP disabled area.
enum OnyxCtpRegionScope {
  app('APP'),
  system('SYSTEM');

  const OnyxCtpRegionScope(this.nativeName);
  final String nativeName;
}

/// Peripheral targeted by the system low-power timeout.
enum OnyxLowWorkType {
  wifi('WIFI'),
  bluetooth('BLUETOOTH'),
  audio('AUDIO');

  const OnyxLowWorkType(this.nativeName);
  final String nativeName;
}

enum OnyxBrightnessType { none, frontLight, warmAndCold, ctm }

enum OnyxLightChannel {
  frontLight('FL'),
  warm('WARM'),
  cold('COLD'),
  ctmBrightness('CTM_BRIGHTNESS'),
  ctmTemperature('CTM_TEMPERATURE');

  const OnyxLightChannel(this.nativeName);
  final String nativeName;
}

enum OnyxScreenResource {
  screensaver('SCREENSAVER'),
  shutdown('SHUTDOWN'),
  wallpaper('WALLPAPER');

  const OnyxScreenResource(this.nativeName);
  final String nativeName;
}

enum OnyxSettingPage {
  network('NETWORK'),
  dateTime('DATE_TIME');

  const OnyxSettingPage(this.nativeName);
  final String nativeName;
}

enum OnyxSystemModule {
  library('OPEN_HOME'),
  shop('OPEN_SHOP'),
  note('OPEN_NOTE'),
  storage('OPEN_STORAGE'),
  apps('OPEN_APPS'),
  settings('OPEN_SETTING'),
  applicationManagement('OPEN_APPLICATION_MANAGEMENT'),
  accountManager('OPEN_ACCOUNT_MANAGER');

  const OnyxSystemModule(this.nativeName);
  final String nativeName;
}

enum OnyxNoteRoute {
  search('SEARCH'),
  backup('BACKUP'),
  commonSetting('COMMON_SETTING'),
  aiSetting('AI_SETTING');

  const OnyxNoteRoute(this.nativeName);
  final String nativeName;
}

enum OnyxPenStyle {
  fountain('FOUNTAIN'),
  neoBrush('NEO_BRUSH'),
  pencil('PENCIL'),
  marker('MARKER'),
  charcoal('CHARCOAL'),
  charcoalV2('CHARCOAL_V2'),
  dash('DASH'),
  squarePen('SQUARE_PEN');

  const OnyxPenStyle(this.nativeName);
  final String nativeName;
}

/// Stylus state machine, mapped to `EpdPenManager`.
enum OnyxPenFingerState {
  start('PEN_START'),
  drawing('PEN_DRAWING'),
  pause('PEN_PAUSE'),
  stop('PEN_STOP');

  const OnyxPenFingerState(this.nativeName);
  final String nativeName;
}

/// TouchHelper writing-area mode.
enum OnyxPenRegionMode {
  single('SINGLE'),
  multi('MULTI');

  const OnyxPenRegionMode(this.nativeName);
  final String nativeName;
}

Map<String, Object?> onyxMap(Object? value) {
  if (value is! Map) {
    throw StateError('Expected a map from the Onyx platform channel.');
  }
  return value.map<String, Object?>((key, item) {
    return MapEntry(key.toString(), item);
  });
}

List<Object?> onyxList(Object? value) {
  if (value == null) return const <Object?>[];
  if (value is! List) {
    throw StateError('Expected a list from the Onyx platform channel.');
  }
  return value.cast<Object?>();
}

bool _bool(Map<String, Object?> map, String key) => map[key] == true;

int _int(Map<String, Object?> map, String key) =>
    (map[key] as num?)?.toInt() ?? 0;

String _string(Map<String, Object?> map, String key) =>
    map[key]?.toString() ?? '';

class OnyxCapabilities {
  const OnyxCapabilities({
    required this.isOnyxDevice,
    required this.supportsEpd,
    required this.supportsPen,
    required this.supportsFrontLight,
    required this.supportsWarmAndColdLight,
    required this.supportsEac,
    required this.supportsHighContrast,
    required this.supportsWallpaper,
    required this.supportsShutdownImage,
    required this.isReaderInstalled,
    required this.isSystemLauncherInstalled,
    required this.isSettingsComponentAvailable,
  });

  factory OnyxCapabilities.fromMap(Map<String, Object?> map) {
    return OnyxCapabilities(
      isOnyxDevice: _bool(map, 'isOnyxDevice'),
      supportsEpd: _bool(map, 'supportsEpd'),
      supportsPen: _bool(map, 'supportsPen'),
      supportsFrontLight: _bool(map, 'supportsFrontLight'),
      supportsWarmAndColdLight: _bool(map, 'supportsWarmAndColdLight'),
      supportsEac: _bool(map, 'supportsEac'),
      supportsHighContrast: _bool(map, 'supportsHighContrast'),
      supportsWallpaper: _bool(map, 'supportsWallpaper'),
      supportsShutdownImage: _bool(map, 'supportsShutdownImage'),
      isReaderInstalled: _bool(map, 'isReaderInstalled'),
      isSystemLauncherInstalled: _bool(map, 'isSystemLauncherInstalled'),
      isSettingsComponentAvailable: _bool(map, 'isSettingsComponentAvailable'),
    );
  }

  final bool isOnyxDevice;
  final bool supportsEpd;
  final bool supportsPen;
  final bool supportsFrontLight;
  final bool supportsWarmAndColdLight;
  final bool supportsEac;
  final bool supportsHighContrast;
  final bool supportsWallpaper;
  final bool supportsShutdownImage;

  /// Whether the NeoReader book reader component can actually be launched.
  final bool isReaderInstalled;

  /// Whether the Onyx launcher (`com.onyx...MainActivity`) can be launched.
  ///
  /// System module navigation depends on this component, not just on the
  /// device being an Onyx device.
  final bool isSystemLauncherInstalled;

  /// Whether the Onyx settings container activity can be launched.
  final bool isSettingsComponentAvailable;

  /// Every capability probed by the plugin, keyed by capability name.
  ///
  /// Useful for rendering a support matrix without listing each field.
  Map<String, bool> toSupportMap() => <String, bool>{
    'onyxDevice': isOnyxDevice,
    'epd': supportsEpd,
    'pen': supportsPen,
    'frontLight': supportsFrontLight,
    'warmAndColdLight': supportsWarmAndColdLight,
    'eac': supportsEac,
    'highContrast': supportsHighContrast,
    'wallpaper': supportsWallpaper,
    'shutdownImage': supportsShutdownImage,
    'reader': isReaderInstalled,
    'systemLauncher': isSystemLauncherInstalled,
    'settingsComponent': isSettingsComponentAvailable,
  };
}

class OnyxDeviceInfo {
  const OnyxDeviceInfo({
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.device,
    required this.product,
    required this.androidRelease,
    required this.sdkInt,
    required this.packageName,
  });

  factory OnyxDeviceInfo.fromMap(Map<String, Object?> map) {
    return OnyxDeviceInfo(
      manufacturer: _string(map, 'manufacturer'),
      brand: _string(map, 'brand'),
      model: _string(map, 'model'),
      device: _string(map, 'device'),
      product: _string(map, 'product'),
      androidRelease: _string(map, 'androidRelease'),
      sdkInt: _int(map, 'sdkInt'),
      packageName: _string(map, 'packageName'),
    );
  }

  final String manufacturer;
  final String brand;
  final String model;
  final String device;
  final String product;
  final String androidRelease;
  final int sdkInt;
  final String packageName;
}

class OnyxStorageInfo {
  const OnyxStorageInfo({
    required this.externalStoragePath,
    required this.externalStorageState,
    required this.removableSdCardPath,
    this.storageRootPath = '',
    this.sdkExternalStoragePath = '',
  });

  factory OnyxStorageInfo.fromMap(Map<String, Object?> map) {
    return OnyxStorageInfo(
      externalStoragePath: _string(map, 'externalStoragePath'),
      externalStorageState: _string(map, 'externalStorageState'),
      removableSdCardPath: _string(map, 'removableSdCardPath'),
      storageRootPath: _string(map, 'storageRootPath'),
      sdkExternalStoragePath: _string(map, 'sdkExternalStoragePath'),
    );
  }

  final String externalStoragePath;
  final String externalStorageState;
  final String removableSdCardPath;
  final String storageRootPath;
  final String sdkExternalStoragePath;
}

class OnyxLightValue {
  const OnyxLightValue({
    required this.channel,
    required this.value,
    required this.max,
    required this.isOn,
  });

  factory OnyxLightValue.fromMap(Map<String, Object?> map) {
    final nativeChannel = _string(map, 'channel');
    return OnyxLightValue(
      channel: OnyxLightChannel.values.firstWhere(
        (value) => value.nativeName == nativeChannel,
      ),
      value: _int(map, 'value'),
      max: _int(map, 'max'),
      isOn: _bool(map, 'isOn'),
    );
  }

  final OnyxLightChannel channel;
  final int value;
  final int max;
  final bool isOn;
}

class OnyxFrontLightState {
  const OnyxFrontLightState({required this.type, required this.channels});

  factory OnyxFrontLightState.fromMap(Map<String, Object?> map) {
    final nativeType = _string(map, 'type');
    final type = switch (nativeType) {
      'FL' => OnyxBrightnessType.frontLight,
      'WARM_AND_COLD' => OnyxBrightnessType.warmAndCold,
      'CTM' => OnyxBrightnessType.ctm,
      _ => OnyxBrightnessType.none,
    };
    return OnyxFrontLightState(
      type: type,
      channels: onyxList(map['channels'])
          .map((item) => OnyxLightValue.fromMap(onyxMap(item)))
          .toList(growable: false),
    );
  }

  final OnyxBrightnessType type;
  final List<OnyxLightValue> channels;
}

class OnyxDictionaryEntry {
  const OnyxDictionaryEntry({
    required this.state,
    required this.dictionaryName,
    required this.keyword,
    required this.explanation,
  });

  factory OnyxDictionaryEntry.fromMap(Map<String, Object?> map) {
    return OnyxDictionaryEntry(
      state: _int(map, 'state'),
      dictionaryName: _string(map, 'dictionaryName'),
      keyword: _string(map, 'keyword'),
      explanation: _string(map, 'explanation'),
    );
  }

  final int state;
  final String dictionaryName;
  final String keyword;
  final String explanation;
}

class OnyxDictionaryResult {
  const OnyxDictionaryResult({required this.state, required this.entries});

  factory OnyxDictionaryResult.fromMap(Map<String, Object?> map) {
    return OnyxDictionaryResult(
      state: _int(map, 'state'),
      entries: onyxList(map['entries'])
          .map((item) => OnyxDictionaryEntry.fromMap(onyxMap(item)))
          .toList(growable: false),
    );
  }

  final int state;
  final List<OnyxDictionaryEntry> entries;
}

class OnyxEacStatus {
  const OnyxEacStatus({
    required this.supported,
    required this.enabled,
    required this.hookEpdc,
    required this.refreshConfigEnabled,
    required this.followSystemRotation,
  });

  factory OnyxEacStatus.fromMap(Map<String, Object?> map) {
    return OnyxEacStatus(
      supported: _bool(map, 'supported'),
      enabled: _bool(map, 'enabled'),
      hookEpdc: _bool(map, 'hookEpdc'),
      refreshConfigEnabled: _bool(map, 'refreshConfigEnabled'),
      followSystemRotation: _bool(map, 'followSystemRotation'),
    );
  }

  final bool supported;
  final bool enabled;
  final bool hookEpdc;
  final bool refreshConfigEnabled;
  final bool followSystemRotation;
}

class OnyxPenPoint {
  const OnyxPenPoint({
    required this.x,
    required this.y,
    required this.pressure,
    required this.size,
    required this.timestamp,
  });

  factory OnyxPenPoint.fromMap(Map<String, Object?> map) {
    return OnyxPenPoint(
      x: (map['x'] as num?)?.toDouble() ?? 0,
      y: (map['y'] as num?)?.toDouble() ?? 0,
      pressure: (map['pressure'] as num?)?.toDouble() ?? 0,
      size: (map['size'] as num?)?.toDouble() ?? 0,
      timestamp: _int(map, 'timestamp'),
    );
  }

  final double x;
  final double y;
  final double pressure;
  final double size;
  final int timestamp;

  Map<String, Object?> toMap() => <String, Object?>{
    'x': x,
    'y': y,
    'pressure': pressure,
    'size': size,
    'timestamp': timestamp,
  };
}

class OnyxPenStroke {
  const OnyxPenStroke({required this.isEraser, required this.points});

  factory OnyxPenStroke.fromMap(Map<String, Object?> map) {
    return OnyxPenStroke(
      isEraser: _bool(map, 'isEraser'),
      points: onyxList(map['points'])
          .map((item) => OnyxPenPoint.fromMap(onyxMap(item)))
          .toList(growable: false),
    );
  }

  final bool isEraser;
  final List<OnyxPenPoint> points;
}

/// Point-filtering algorithms of 1.5.9 `TouchPointProcessor`.
enum OnyxStrokeFilterAlgorithm {
  rdp('RDP'),
  uniform('UNIFORM');

  const OnyxStrokeFilterAlgorithm(this.nativeName);
  final String nativeName;
}

/// Point-filter result. SDK `TouchPointFilterStats` only logs; the plugin counts points.
class OnyxStrokeFilterResult {
  const OnyxStrokeFilterResult({
    required this.points,
    required this.originalCount,
    required this.filteredCount,
  });

  factory OnyxStrokeFilterResult.fromMap(Map<String, Object?> map) {
    return OnyxStrokeFilterResult(
      points: onyxList(map['points'])
          .map((item) => OnyxPenPoint.fromMap(onyxMap(item)))
          .toList(growable: false),
      originalCount: _int(map, 'originalCount'),
      filteredCount: _int(map, 'filteredCount'),
    );
  }

  final List<OnyxPenPoint> points;
  final int originalCount;
  final int filteredCount;
}

/// Rectangle relative to the native view top-left (logical pixels).
class OnyxRect {
  const OnyxRect(this.left, this.top, this.right, this.bottom);

  Map<String, Object?> toMap() => <String, Object?>{
    'left': left,
    'top': top,
    'right': right,
    'bottom': bottom,
  };

  final double left;
  final double top;
  final double right;
  final double bottom;
}

/// 1.3.7 `StrokeConfig`: per-segment stroke types for screen writing areas.
class OnyxStrokeRegionConfig {
  const OnyxStrokeRegionConfig({
    this.strokeStyle = 0,
    this.strokeWidth = 3,
    this.strokeColor = 0xFF000000,
    this.eraserEnabled = false,
    this.eraserPainter = 0,
    this.penButton = '',
    this.params = const <double>[],
  });

  Map<String, Object?> toMap() => <String, Object?>{
    'strokeStyle': strokeStyle,
    'strokeWidth': strokeWidth,
    'strokeColor': strokeColor,
    'eraserEnabled': eraserEnabled,
    'eraserPainter': eraserPainter,
    'penButton': penButton,
    'params': params,
  };

  final int strokeStyle;
  final double strokeWidth;
  final int strokeColor;
  final bool eraserEnabled;
  final int eraserPainter;
  final String penButton;
  final List<double> params;
}

/// Touch phases of the `EpdPenManager` instance pipeline.
enum OnyxManagedPenPhase {
  down('DOWN'),
  move('MOVE'),
  up('UP');

  const OnyxManagedPenPhase(this.nativeName);
  final String nativeName;
}

/// Legacy EPD feature flags. Some require an attached Activity to affect the current view.
enum OnyxEpdFeature {
  regal('REGAL'),
  nightMode('NIGHT_MODE'),
  colorAdjust('COLOR_ADJUST'),
  colorCu('COLOR_CU'),
  systemFastMode('SYSTEM_FAST_MODE'),
  ctpPower('CTP_POWER'),
  emtpPower('EMTP_POWER'),
  a2ForView('A2_FOR_VIEW'),
  scribbleMode('SCRIBBLE_MODE'),
  screenHandWriting('SCREEN_HAND_WRITING');

  const OnyxEpdFeature(this.nativeName);
  final String nativeName;
}

/// All SDK `UpdateMode` values, for full refresh, view refresh and holdDisplay.
enum OnyxUpdateMode {
  none('None'),
  du('DU'),
  du4('DU4'),
  gu('GU'),
  guFast('GU_FAST'),
  gc('GC'),
  gcc('GCC'),
  deepGc('DEEP_GC'),
  animation('ANIMATION'),
  animationQuality('ANIMATION_QUALITY'),
  animationMono('ANIMATION_MONO'),
  animationX('ANIMATION_X'),
  gc4('GC4'),
  regal('REGAL'),
  regalD('REGAL_D'),
  regalPlus('REGAL_PLUS'),
  duQuality('DU_QUALITY'),
  handwritingRepaint('HAND_WRITING_REPAINT_MODE');

  const OnyxUpdateMode(this.nativeName);
  final String nativeName;
}

class OnyxEpdStatus {
  const OnyxEpdStatus({
    required this.supportRegal,
    required this.regalEnabled,
    required this.usingRegal,
    required this.nightModeSupported,
    required this.inFastMode,
    required this.inSystemFastMode,
    required this.ctpPowerOn,
    required this.emtpPowerOn,
    required this.gcInterval,
  });

  factory OnyxEpdStatus.fromMap(Map<String, Object?> map) => OnyxEpdStatus(
    supportRegal: _bool(map, 'supportRegal'),
    regalEnabled: _bool(map, 'regalEnabled'),
    usingRegal: _bool(map, 'usingRegal'),
    nightModeSupported: _bool(map, 'nightModeSupported'),
    inFastMode: _bool(map, 'inFastMode'),
    inSystemFastMode: _bool(map, 'inSystemFastMode'),
    ctpPowerOn: _bool(map, 'ctpPowerOn'),
    emtpPowerOn: _bool(map, 'emtpPowerOn'),
    gcInterval: _int(map, 'gcInterval'),
  );

  final bool supportRegal;
  final bool regalEnabled;
  final bool usingRegal;
  final bool nightModeSupported;
  final bool inFastMode;
  final bool inSystemFastMode;
  final bool ctpPowerOn;
  final bool emtpPowerOn;
  final int gcInterval;
}

/// EPD/touch panel sizes and the 3x3 transform from raw points to screen.
class OnyxScreenMetrics {
  const OnyxScreenMetrics({
    required this.epdWidth,
    required this.epdHeight,
    required this.touchWidth,
    required this.touchHeight,
    required this.rawTouchMatrix,
  });

  factory OnyxScreenMetrics.fromMap(Map<String, Object?> map) =>
      OnyxScreenMetrics(
        epdWidth: (map['epdWidth'] as num?)?.toDouble() ?? 0,
        epdHeight: (map['epdHeight'] as num?)?.toDouble() ?? 0,
        touchWidth: (map['touchWidth'] as num?)?.toDouble() ?? 0,
        touchHeight: (map['touchHeight'] as num?)?.toDouble() ?? 0,
        rawTouchMatrix: onyxList(map['rawTouchMatrix'])
            .map((item) => (item as num?)?.toDouble() ?? 0)
            .toList(growable: false),
      );

  final double epdWidth;
  final double epdHeight;
  final double touchWidth;
  final double touchHeight;
  final List<double> rawTouchMatrix;
}

class OnyxGlobalContrast {
  const OnyxGlobalContrast({
    required this.level,
    required this.maxLevel,
    required this.highContrastEnabled,
  });

  factory OnyxGlobalContrast.fromMap(Map<String, Object?> map) =>
      OnyxGlobalContrast(
        level: _int(map, 'level'),
        maxLevel: _int(map, 'maxLevel'),
        highContrastEnabled: _bool(map, 'highContrastEnabled'),
      );

  final int level;
  final int maxLevel;
  final bool highContrastEnabled;
}

class OnyxLightChannelDetail {
  const OnyxLightChannelDetail({
    required this.type,
    required this.value,
    required this.values,
    required this.index,
    required this.maxIndex,
    required this.isOn,
  });

  factory OnyxLightChannelDetail.fromMap(Map<String, Object?> map) =>
      OnyxLightChannelDetail(
        type: _int(map, 'type'),
        value: _int(map, 'value'),
        values: onyxList(map['values']).map(_intValue).toList(growable: false),
        index: _int(map, 'index'),
        maxIndex: _int(map, 'maxIndex'),
        isOn: _bool(map, 'isOn'),
      );

  final int type;
  final int value;
  final List<int> values;
  final int index;
  final int maxIndex;
  final bool isOn;
}

int _intValue(Object? item) => (item as num?)?.toInt() ?? 0;

class OnyxDeviceStatus {
  const OnyxDeviceStatus({
    required this.serial,
    required this.cpuId,
    required this.uniqueId,
    required this.applicationName,
    required this.applicationFingerprint,
    required this.batteryPercent,
    required this.densityDpi,
    required this.statusBarHeight,
    required this.isInteractive,
    required this.isLandscape,
    required this.autoRotationEnabled,
    required this.multiWindow,
    required this.fingerprintSupported,
  });

  factory OnyxDeviceStatus.fromMap(Map<String, Object?> map) =>
      OnyxDeviceStatus(
        serial: _string(map, 'serial'),
        cpuId: _string(map, 'cpuId'),
        uniqueId: _string(map, 'uniqueId'),
        applicationName: _string(map, 'applicationName'),
        applicationFingerprint: _string(map, 'applicationFingerprint'),
        batteryPercent: _int(map, 'batteryPercent'),
        densityDpi: (map['densityDpi'] as num?)?.toDouble() ?? 0,
        statusBarHeight: _int(map, 'statusBarHeight'),
        isInteractive: _bool(map, 'isInteractive'),
        isLandscape: _bool(map, 'isLandscape'),
        autoRotationEnabled: _bool(map, 'autoRotationEnabled'),
        multiWindow: _bool(map, 'multiWindow'),
        fingerprintSupported: _bool(map, 'fingerprintSupported'),
      );

  final String serial;
  final String cpuId;
  final String uniqueId;
  final String applicationName;
  final String applicationFingerprint;
  final int batteryPercent;
  final double densityDpi;
  final int statusBarHeight;
  final bool isInteractive;
  final bool isLandscape;
  final bool autoRotationEnabled;
  final bool multiWindow;
  final bool fingerprintSupported;
}

/// Optional TouchHelper switches; unset fields are left unchanged.
class OnyxPenOptions {
  const OnyxPenOptions({
    this.brushRawDrawingEnabled,
    this.eraserRawDrawingEnabled,
    this.eraserPainter,
    this.sideBtnErase,
    this.filterRepeatMovePoint,
    this.postInputEvent,
    this.touchListenerEnabled,
    this.hostViewScrollListenerEnabled,
    this.penDebugEnabled,
    this.rawInputReaderEnabled,
    this.fingerTouchPressureEnabled,
    this.fingerTouchPressure,
    this.onlyFingerTouch,
  });

  Map<String, Object?> toMap() => <String, Object?>{
    'brushRawDrawingEnabled': ?brushRawDrawingEnabled,
    'eraserRawDrawingEnabled': ?eraserRawDrawingEnabled,
    'eraserPainter': ?eraserPainter,
    'sideBtnErase': ?sideBtnErase,
    'filterRepeatMovePoint': ?filterRepeatMovePoint,
    'postInputEvent': ?postInputEvent,
    'touchListenerEnabled': ?touchListenerEnabled,
    'hostViewScrollListenerEnabled': ?hostViewScrollListenerEnabled,
    'penDebugEnabled': ?penDebugEnabled,
    'rawInputReaderEnabled': ?rawInputReaderEnabled,
    'fingerTouchPressureEnabled': ?fingerTouchPressureEnabled,
    'fingerTouchPressure': ?fingerTouchPressure,
    'onlyFingerTouch': ?onlyFingerTouch,
  };

  final bool? brushRawDrawingEnabled;
  final bool? eraserRawDrawingEnabled;
  final int? eraserPainter;
  final bool? sideBtnErase;
  final bool? filterRepeatMovePoint;
  final bool? postInputEvent;
  final bool? touchListenerEnabled;
  final bool? hostViewScrollListenerEnabled;
  final bool? penDebugEnabled;
  final bool? rawInputReaderEnabled;
  final bool? fingerTouchPressureEnabled;
  final double? fingerTouchPressure;
  final bool? onlyFingerTouch;
}

class OnyxPenState {
  const OnyxPenState({
    required this.created,
    required this.inputEnabled,
    required this.renderEnabled,
  });

  factory OnyxPenState.fromMap(Map<String, Object?> map) => OnyxPenState(
    created: _bool(map, 'created'),
    inputEnabled: _bool(map, 'inputEnabled'),
    renderEnabled: _bool(map, 'renderEnabled'),
  );

  final bool created;
  final bool inputEnabled;
  final bool renderEnabled;
}

/// Coordinate mapping direction between View / EPD / raw touch spaces.
enum OnyxPointMapping {
  toView('TO_VIEW'),
  toEpd('TO_EPD'),
  toRawTouch('TO_RAW_TOUCH');

  const OnyxPointMapping(this.nativeName);
  final String nativeName;
}

/// High-level front-light info from `FrontLightController`.
class OnyxFrontLightDetail {
  const OnyxFrontLightDetail({
    required this.brightnessMinimum,
    required this.brightnessMaximum,
    required this.brightness,
    required this.valueMin,
    required this.valueMax,
    required this.lightOn,
    required this.hasFl,
    required this.hasCtm,
    required this.warmLightOn,
    required this.coldLightOn,
    required this.warmConfigValue,
    required this.coldConfigValue,
    required this.warmValues,
    required this.coldValues,
    required this.valueList,
  });

  factory OnyxFrontLightDetail.fromMap(Map<String, Object?> map) =>
      OnyxFrontLightDetail(
        brightnessMinimum: _int(map, 'brightnessMinimum'),
        brightnessMaximum: _int(map, 'brightnessMaximum'),
        brightness: _int(map, 'brightness'),
        valueMin: _int(map, 'valueMin'),
        valueMax: _int(map, 'valueMax'),
        lightOn: _bool(map, 'lightOn'),
        hasFl: _bool(map, 'hasFl'),
        hasCtm: _bool(map, 'hasCtm'),
        warmLightOn: _bool(map, 'warmLightOn'),
        coldLightOn: _bool(map, 'coldLightOn'),
        warmConfigValue: _int(map, 'warmConfigValue'),
        coldConfigValue: _int(map, 'coldConfigValue'),
        warmValues: onyxList(map['warmValues'])
            .map(_intValue)
            .toList(growable: false),
        coldValues: onyxList(map['coldValues'])
            .map(_intValue)
            .toList(growable: false),
        valueList: onyxList(map['valueList'])
            .map(_intValue)
            .toList(growable: false),
      );

  final int brightnessMinimum;
  final int brightnessMaximum;
  final int brightness;
  final int valueMin;
  final int valueMax;
  final bool lightOn;
  final bool hasFl;
  final bool hasCtm;
  final bool warmLightOn;
  final bool coldLightOn;
  final int warmConfigValue;
  final int coldConfigValue;
  final List<int> warmValues;
  final List<int> coldValues;
  final List<int> valueList;
}

/// Hardware and active-pen state from `BaseDevice`; safe defaults are used when a field is unavailable.
class OnyxHardwareStatus {
  const OnyxHardwareStatus({
    required this.hasWifi,
    required this.hasBluetooth,
    required this.hasAudio,
    required this.activePenEnable,
    required this.activePenSupported,
    required this.activePenBatteryLevel,
    required this.activePenMacAddress,
    required this.activePenHapticType,
    required this.activePenHapticStrength,
    required this.penHapticEnabled,
    required this.wirelessCharging,
    required this.wirelessChargingBatteryLevel,
    required this.powerSavedMode,
    required this.hallControl,
    required this.touchpadEnable,
    required this.tfCard,
    required this.usbStorage,
    required this.primaryStorageRemovable,
    required this.ipAddress,
    required this.bluetoothAddress,
    required this.powerOffTimeout,
    required this.standbyTimeout,
  });

  factory OnyxHardwareStatus.fromMap(Map<String, Object?> map) =>
      OnyxHardwareStatus(
        hasWifi: _bool(map, 'hasWifi'),
        hasBluetooth: _bool(map, 'hasBluetooth'),
        hasAudio: _bool(map, 'hasAudio'),
        activePenEnable: _bool(map, 'activePenEnable'),
        activePenSupported: _bool(map, 'activePenSupported'),
        activePenBatteryLevel: _int(map, 'activePenBatteryLevel'),
        activePenMacAddress: _string(map, 'activePenMacAddress'),
        activePenHapticType: _int(map, 'activePenHapticType'),
        activePenHapticStrength: _int(map, 'activePenHapticStrength'),
        penHapticEnabled: _bool(map, 'penHapticEnabled'),
        wirelessCharging: _bool(map, 'wirelessCharging'),
        wirelessChargingBatteryLevel: _int(map, 'wirelessChargingBatteryLevel'),
        powerSavedMode: _bool(map, 'powerSavedMode'),
        hallControl: _bool(map, 'hallControl'),
        touchpadEnable: _bool(map, 'touchpadEnable'),
        tfCard: _bool(map, 'tfCard'),
        usbStorage: _bool(map, 'usbStorage'),
        primaryStorageRemovable: _bool(map, 'primaryStorageRemovable'),
        ipAddress: _string(map, 'ipAddress'),
        bluetoothAddress: _string(map, 'bluetoothAddress'),
        powerOffTimeout: _int(map, 'powerOffTimeout'),
        standbyTimeout: _int(map, 'standbyTimeout'),
      );

  final bool hasWifi;
  final bool hasBluetooth;
  final bool hasAudio;
  final bool activePenEnable;
  final bool activePenSupported;
  final int activePenBatteryLevel;
  final String activePenMacAddress;
  final int activePenHapticType;
  final int activePenHapticStrength;
  final bool penHapticEnabled;
  final bool wirelessCharging;
  final int wirelessChargingBatteryLevel;
  final bool powerSavedMode;
  final bool hallControl;
  final bool touchpadEnable;
  final bool tfCard;
  final bool usbStorage;
  final bool primaryStorageRemovable;
  final String ipAddress;
  final String bluetoothAddress;
  final int powerOffTimeout;
  final int standbyTimeout;
}

/// Network and WiFi state from `NetworkUtil` and Android `WifiManager`.
class OnyxNetworkStatus {
  const OnyxNetworkStatus({
    required this.connected,
    required this.wifiConnected,
    required this.wifiEnabled,
    required this.mobileDataEnabled,
    required this.ssid,
    required this.bssid,
    required this.macAddress,
    required this.signalLevel,
    required this.linkSpeedMbps,
  });

  factory OnyxNetworkStatus.fromMap(Map<String, Object?> map) =>
      OnyxNetworkStatus(
        connected: _bool(map, 'connected'),
        wifiConnected: _bool(map, 'wifiConnected'),
        wifiEnabled: _bool(map, 'wifiEnabled'),
        mobileDataEnabled: _bool(map, 'mobileDataEnabled'),
        ssid: _string(map, 'ssid'),
        bssid: _string(map, 'bssid'),
        macAddress: _string(map, 'macAddress'),
        signalLevel: _int(map, 'signalLevel'),
        linkSpeedMbps: _int(map, 'linkSpeedMbps'),
      );

  final bool connected;
  final bool wifiConnected;
  final bool wifiEnabled;
  final bool mobileDataEnabled;
  final String ssid;
  final String bssid;
  final String macAddress;
  final int signalLevel;
  final int linkSpeedMbps;
}

/// Directory set recognized by the SDK.
class OnyxEnvironmentPaths {
  const OnyxEnvironmentPaths({
    required this.storageRoot,
    required this.externalStorage,
    required this.removableSdCard,
    required this.appData,
    required this.appFiles,
    required this.appCache,
    required this.download,
    required this.books,
    required this.documents,
  });

  factory OnyxEnvironmentPaths.fromMap(Map<String, Object?> map) =>
      OnyxEnvironmentPaths(
        storageRoot: _string(map, 'storageRoot'),
        externalStorage: _string(map, 'externalStorage'),
        removableSdCard: _string(map, 'removableSdCard'),
        appData: _string(map, 'appData'),
        appFiles: _string(map, 'appFiles'),
        appCache: _string(map, 'appCache'),
        download: _string(map, 'download'),
        books: _string(map, 'books'),
        documents: _string(map, 'documents'),
      );

  final String storageRoot;
  final String externalStorage;
  final String removableSdCard;
  final String appData;
  final String appFiles;
  final String appCache;
  final String download;
  final String books;
  final String documents;
}

/// Screen-saver configuration snapshot from `ScreenSaverManager`.
class OnyxScreenSaverConfig {
  const OnyxScreenSaverConfig({
    required this.name,
    required this.targetFormat,
    required this.targetDir,
    required this.initialNumber,
    required this.picRotateDegrees,
    required this.sourcePicPath,
    required this.targetPicPath,
    required this.fullScreenPhysicalHeight,
    required this.fullScreenPhysicalWidth,
    required this.convertToGrayScale,
  });

  factory OnyxScreenSaverConfig.fromMap(Map<String, Object?> map) =>
      OnyxScreenSaverConfig(
        name: _string(map, 'name'),
        targetFormat: _string(map, 'targetFormat'),
        targetDir: _string(map, 'targetDir'),
        initialNumber: _int(map, 'initialNumber'),
        picRotateDegrees: _int(map, 'picRotateDegrees'),
        sourcePicPath: _string(map, 'sourcePicPath'),
        targetPicPath: _string(map, 'targetPicPath'),
        fullScreenPhysicalHeight: _int(map, 'fullScreenPhysicalHeight'),
        fullScreenPhysicalWidth: _int(map, 'fullScreenPhysicalWidth'),
        convertToGrayScale: _bool(map, 'convertToGrayScale'),
      );

  final String name;
  final String targetFormat;
  final String targetDir;
  final int initialNumber;
  final int picRotateDegrees;
  final String sourcePicPath;
  final String targetPicPath;
  final int fullScreenPhysicalHeight;
  final int fullScreenPhysicalWidth;
  final bool convertToGrayScale;
}

/// Online version check result from `FirmwareUpdateRequest`.
class OnyxFirmwareUpdateInfo {
  const OnyxFirmwareUpdateInfo({
    required this.available,
    required this.valid,
    required this.fingerprint,
    required this.url,
    required this.changeLog,
  });

  factory OnyxFirmwareUpdateInfo.fromMap(Map<String, Object?> map) =>
      OnyxFirmwareUpdateInfo(
        available: _bool(map, 'available'),
        valid: _bool(map, 'valid'),
        fingerprint: _string(map, 'fingerprint'),
        url: _string(map, 'url'),
        changeLog: _string(map, 'changeLog'),
      );

  final bool available;
  final bool valid;
  final String fingerprint;
  final String url;
  final String changeLog;
}
