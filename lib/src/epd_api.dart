import 'api_base.dart';
import 'models.dart';

final class OnyxEpdApi extends OnyxApiBase {
  const OnyxEpdApi();

  Future<OnyxRefreshMode> getRefreshMode() async {
    final result = await invoke<String>('epd.getRefreshMode');
    return OnyxRefreshMode.values.firstWhere(
      (mode) => mode.nativeName == result,
      orElse: () => OnyxRefreshMode.normal,
    );
  }

  Future<void> setRefreshMode(OnyxRefreshMode mode) {
    return invoke<void>('epd.setRefreshMode', <String, Object?>{
      'mode': mode.nativeName,
    });
  }

  Future<void> setGcInterval(int interval) {
    if (interval < 1) {
      throw ArgumentError.value(interval, 'interval', 'Must be at least 1.');
    }
    return invoke<void>('epd.setGcInterval', <String, Object?>{
      'interval': interval,
    });
  }

  Future<void> partialRefresh({bool regal = false}) {
    return invoke<void>('epd.partialRefresh', <String, Object?>{
      'regal': regal,
    });
  }

  Future<void> fullRefresh() => invoke<void>('epd.fullRefresh');

  Future<void> setAnimationMode(bool enabled) {
    return invoke<void>('epd.setAnimationMode', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> setAppUpdateMode(OnyxAppUpdateMode mode) {
    return invoke<void>('epd.setAppUpdateMode', <String, Object?>{
      'mode': mode.nativeName,
    });
  }

  /// Apply a one-shot fast refresh.
  ///
  /// When enabled, uses `UpdateMode.ANIMATION_X`; disabling clears the one-shot setting.
  /// Distinct from the app-level refresh of [setAppUpdateMode].
  Future<void> setTransientUpdate(bool enabled) {
    return invoke<void>('epd.setTransientUpdate', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<bool> isHighContrastEnabled() async {
    return await invoke<bool>('epd.isHighContrastEnabled') ?? false;
  }

  Future<void> setHighContrastEnabled(bool enabled) {
    return invoke<void>('epd.setHighContrastEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Toggle jitter handling (added in onyxsdk-device 1.3.7).
  Future<void> setDitherEnabled(bool enabled) {
    return invoke<void>('epd.setDitherEnabled', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Adjust display brightness; the range is firmware-defined.
  Future<void> setDisplayBrightness(int value) {
    return invoke<void>('epd.setDisplayBrightness', <String, Object?>{
      'value': value,
    });
  }

  /// Adjust display saturation; the range is firmware-defined.
  Future<void> setDisplaySaturation(int value) {
    return invoke<void>('epd.setDisplaySaturation', <String, Object?>{
      'value': value,
    });
  }

  /// Enable night mode and clear the screen (added in onyxsdk-device 1.3.7).
  Future<void> enableNightModeAndClear() =>
      invoke<void>('epd.enableNightModeAndClear');

  /// Enable Regal+ refresh for the current view (added in onyxsdk-device 1.3.7).
  Future<void> setUpRegalPlus() => invoke<void>('epd.setUpRegalPlus');

  /// Query aggregated EPD state: Regal, night mode, fast refresh, CTP/EMTP power and GC interval.
  Future<OnyxEpdStatus> getStatus() async {
    final result = await invoke<Object?>('epd.getStatus');
    return OnyxEpdStatus.fromMap(onyxMap(result));
  }

  /// Toggle an EPD feature (see [OnyxEpdFeature]).
  Future<void> setFeature(OnyxEpdFeature feature, {required bool enabled}) {
    return invoke<void>('epd.setFeature', <String, Object?>{
      'feature': feature.nativeName,
      'enabled': enabled,
    });
  }

  /// Adjust color filter, gamma and monochrome level; omitted items are unchanged.
  Future<void> applyDisplayTuning({
    int? colorFilter,
    int? monoLevel,
    bool? gammaEnabled,
    int? gammaValue,
  }) {
    return invoke<void>('epd.applyDisplayTuning', <String, Object?>{
      'colorFilter': ?colorFilter,
      'monoLevel': ?monoLevel,
      'gammaEnabled': ?gammaEnabled,
      'gammaValue': ?gammaValue,
    });
  }

  /// Run a full refresh with the SDK full `UpdateMode`.
  Future<void> refreshWithMode(OnyxUpdateMode mode) {
    return invoke<void>('epd.refreshWithMode', <String, Object?>{
      'mode': mode.nativeName,
    });
  }

  Future<void> applyGCOnce() => invoke<void>('epd.applyGCOnce');

  Future<void> waitForUpdateFinished() =>
      invoke<void>('epd.waitForUpdateFinished');

  /// Hold the display without refresh; [durationMs] is firmware-defined, usually 0.
  Future<void> holdDisplay({
    required bool hold,
    required OnyxUpdateMode mode,
    int durationMs = 0,
  }) {
    return invoke<void>('epd.holdDisplay', <String, Object?>{
      'hold': hold,
      'mode': mode.nativeName,
      'durationMs': durationMs,
    });
  }

  /// Set the default refresh mode for the current Activity view; null restores the default.
  Future<void> setViewUpdateMode(OnyxUpdateMode? mode) {
    return invoke<void>('epd.setViewUpdateMode', <String, Object?>{
      'mode': ?mode?.nativeName,
    });
  }

  /// EPD/touch sizes and the 3x3 transform from raw points to screen.
  Future<OnyxScreenMetrics> getScreenMetrics() async {
    final result = await invoke<Object?>('epd.getScreenMetrics');
    return OnyxScreenMetrics.fromMap(onyxMap(result));
  }

  Future<OnyxGlobalContrast> getGlobalContrast() async {
    final result = await invoke<Object?>('epd.getGlobalContrast');
    return OnyxGlobalContrast.fromMap(onyxMap(result));
  }

  Future<bool> setGlobalContrast(int level) async {
    return await invoke<bool>('epd.setGlobalContrast', <String, Object?>{
          'level': level,
        }) ??
        false;
  }

  /// System default refresh mode, applied to windows without an explicit view mode.
  Future<OnyxUpdateMode> getSystemUpdateMode() async {
    final result = await invoke<String>('epd.getSystemUpdateMode');
    return _updateMode(result) ?? OnyxUpdateMode.none;
  }

  Future<void> setSystemUpdateMode(OnyxUpdateMode mode) {
    return invoke<void>('epd.setSystemUpdateMode', <String, Object?>{
      'mode': mode.nativeName,
    });
  }

  /// App-level refresh mode (`UpdateOption`), a fuller equivalent of [setAppUpdateMode].
  Future<OnyxUpdateOption> getAppRefreshMode() async {
    final result = await invoke<String>('epd.getAppRefreshMode');
    return OnyxUpdateOption.values.firstWhere(
      (option) => option.nativeName == result,
      orElse: () => OnyxUpdateOption.normal,
    );
  }

  Future<void> setAppRefreshMode(OnyxUpdateOption option) {
    return invoke<void>('epd.setAppRefreshMode', <String, Object?>{
      'option': option.nativeName,
    });
  }

  /// Firmware display scheme ID; meaning is device-defined.
  Future<void> setDisplayScheme(int scheme) {
    return invoke<void>('epd.setDisplayScheme', <String, Object?>{
      'scheme': scheme,
    });
  }

  Future<bool> isDeepGcMode() async {
    return await invoke<bool>('epd.isDeepGcMode') ?? false;
  }

  Future<void> useFastScheme() => invoke<void>('epd.useFastScheme');

  Future<void> setTrigger(int trigger) {
    return invoke<void>('epd.setTrigger', <String, Object?>{
      'trigger': trigger,
    });
  }

  /// EPD acceleration level; 0 usually restores the default.
  Future<void> setEpdTurbo(int level) {
    if (level < 0) {
      throw ArgumentError.value(level, 'level', 'Must not be negative.');
    }
    return invoke<void>('epd.setEpdTurbo', <String, Object?>{'level': level});
  }

  Future<void> useGCForNewSurface(bool enabled) {
    return invoke<void>('epd.useGCForNewSurface', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> setAutoSyncBufEnable(bool enabled) {
    return invoke<void>('epd.setAutoSyncBufEnable', <String, Object?>{
      'enabled': enabled,
    });
  }

  Future<void> fillWhiteOnWakeup(
    bool enabled, {
    OnyxUpdateMode mode = OnyxUpdateMode.gc,
  }) {
    return invoke<void>('epd.fillWhiteOnWakeup', <String, Object?>{
      'enabled': enabled,
      'mode': mode.nativeName,
    });
  }

  /// Reset the EPD controller to firmware defaults.
  Future<void> resetEpd() => invoke<void>('epd.resetEpd');

  /// Refresh using the GC interval; [regal] selects the Regal variant.
  Future<void> gcRefresh({bool regal = false}) {
    return invoke<void>('epd.gcRefresh', <String, Object?>{'regal': regal});
  }

  Future<void> byPass(int value) {
    return invoke<void>('epd.byPass', <String, Object?>{'value': value});
  }

  Future<void> resetEpdPost() => invoke<void>('epd.resetEpdPost');

  /// Toggle the EPD pen style (SDK fixes it to FILL / ROUND / ROUND).
  Future<void> setPainterStyle(bool enabled) {
    return invoke<void>('epd.setPainterStyle', <String, Object?>{
      'enabled': enabled,
    });
  }

  /// Set CTP (touch) disabled areas; [excludeRects] marks areas where touch stays enabled.
  Future<void> setCtpDisableRegion(
    List<OnyxRect> rects, {
    OnyxCtpRegionScope scope = OnyxCtpRegionScope.app,
    List<OnyxRect>? excludeRects,
  }) {
    return invoke<void>('epd.setCtpDisableRegion', <String, Object?>{
      'scope': scope.nativeName,
      'rects': rects.map((rect) => rect.toMap()).toList(growable: false),
      'excludeRects': (excludeRects ?? const <OnyxRect>[])
          .map((rect) => rect.toMap())
          .toList(growable: false),
    });
  }

  Future<void> resetCtpDisableRegion({
    OnyxCtpRegionScope scope = OnyxCtpRegionScope.app,
  }) {
    return invoke<void>('epd.resetCtpDisableRegion', <String, Object?>{
      'scope': scope.nativeName,
    });
  }

  Future<void> setHandwritingRegionLimit(List<OnyxRect> rects) {
    return invoke<void>('epd.setHandwritingRegionLimit', <String, Object?>{
      'rects': rects.map((rect) => rect.toMap()).toList(growable: false),
    });
  }

  Future<void> setHandwritingRegionMode(int mode) {
    return invoke<void>('epd.setHandwritingRegionMode', <String, Object?>{
      'mode': mode,
    });
  }

  Future<void> setHandwritingRegionExclude(List<OnyxRect> rects) {
    return invoke<void>('epd.setHandwritingRegionExclude', <String, Object?>{
      'rects': rects.map((rect) => rect.toMap()).toList(growable: false),
    });
  }

  Future<void> handwritingRepaint(OnyxRect rect) {
    return invoke<void>('epd.handwritingRepaint', <String, Object?>{
      'rect': rect.toMap(),
    });
  }

  Future<void> setUpdListSize(int size) {
    return invoke<void>('epd.setUpdListSize', <String, Object?>{'size': size});
  }

  Future<void> resetUpdListSize() => invoke<void>('epd.resetUpdListSize');

  static OnyxUpdateMode? _updateMode(String? value) {
    for (final mode in OnyxUpdateMode.values) {
      if (mode.nativeName == value) return mode;
    }
    return null;
  }
}
