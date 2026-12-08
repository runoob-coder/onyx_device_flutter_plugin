// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Onyx Device Plugin';

  @override
  String get clearResult => 'Clear result';

  @override
  String get switchOn => 'On';

  @override
  String get switchOff => 'Off';

  @override
  String actionRunning(Object label) {
    return '$label (running…)';
  }

  @override
  String actionFailed(Object error, Object label) {
    return '$label failed: $error';
  }

  @override
  String actionSucceeded(Object label) {
    return '$label succeeded';
  }

  @override
  String actionResult(Object label, Object message) {
    return '$label: $message';
  }

  @override
  String get read => 'Read';

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Retry';

  @override
  String get unsupported => 'Not supported';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get noData => 'No data';

  @override
  String get success => 'Success';

  @override
  String get capabilityOnyxDevice => 'Onyx device';

  @override
  String get capabilityEpd => 'E-ink refresh';

  @override
  String get capabilityPen => 'Stylus';

  @override
  String get capabilityFrontLight => 'Front light';

  @override
  String get capabilityWarmAndColdLight => 'Warm/cold light';

  @override
  String get capabilityEac => 'EAC';

  @override
  String get capabilityHighContrast => 'High contrast';

  @override
  String get capabilityWallpaper => 'Wallpaper';

  @override
  String get capabilityShutdownImage => 'Shutdown image';

  @override
  String get capabilityReader => 'NeoReader';

  @override
  String get capabilitySystemLauncher => 'System launcher';

  @override
  String get capabilitySettingsComponent => 'System settings component';

  @override
  String get recheckCapabilities => 'Recheck capabilities';

  @override
  String get deviceOverview => 'Device overview';

  @override
  String get functionModules => 'Modules';

  @override
  String modulesAvailable(Object available, Object total) {
    return '$available / $total available';
  }

  @override
  String capabilitiesAvailable(Object available, Object total) {
    return '$available/$total available';
  }

  @override
  String capabilitiesSupported(Object supported, Object total) {
    return '$supported / $total capabilities supported';
  }

  @override
  String get demoTips => 'Demo tips';

  @override
  String get demoTipsHint =>
      'Quickly locate usable capabilities on a real BOOX device';

  @override
  String get tipResultBar =>
      'Tap a button to run a plugin call; failures include the native code / message.';

  @override
  String get tipEac =>
      'EAC, CTM and system setting writes need a system signature or adb authorization; ordinary devices return a permission error.';

  @override
  String get tipPenWebView =>
      'The stylus and e-ink WebView use AndroidView and only work on Android devices.';

  @override
  String get tipPlatformView =>
      'See \"Device testing guide\" in the README for manual PlatformView stroke verification.';

  @override
  String probeFailed(Object error) {
    return 'Capability probe failed: $error\nModules can still be opened; calls return the specific reason.';
  }

  @override
  String get probingCapabilities => 'Detecting device capabilities…';

  @override
  String get unsupportedDeviceNotice =>
      'This device is not recognized as a BOOX device: system-dependent modules are marked unavailable but can still be opened to see the returned error.';

  @override
  String get viewDetails => 'View capability details';

  @override
  String get hideDetails => 'Hide capability details';

  @override
  String get supported => 'Supported';

  @override
  String get notSupported => 'Not supported';

  @override
  String get systemLauncherUnavailable => 'System launcher unavailable';

  @override
  String get moduleDeviceInfoTitle => 'Device information';

  @override
  String get moduleDeviceInfoSubtitle =>
      'Model, OS version, storage paths, firmware information';

  @override
  String get moduleEpdTitle => 'Screen refresh';

  @override
  String get moduleEpdSubtitle =>
      'Partial/full refresh, refresh presets, app refresh modes';

  @override
  String get moduleFrontLightTitle => 'Front light & color temperature';

  @override
  String get moduleFrontLightSubtitle =>
      'Single front light, warm/cold light, CTM brightness and temperature';

  @override
  String get moduleSystemTitle => 'System integration';

  @override
  String get moduleSystemSubtitle =>
      'Full screen, settings, launcher modules, rotation';

  @override
  String get moduleContentTitle => 'Content & reading';

  @override
  String get moduleContentSubtitle =>
      'Dictionary, screen saver/shutdown image/wallpaper, NeoReader';

  @override
  String get moduleEacTitle => 'EAC optimization';

  @override
  String get moduleEacSubtitle =>
      'EAC switches, refresh settings, follow system rotation';

  @override
  String get modulePenTitle => 'Low-latency writing';

  @override
  String get modulePenSubtitle =>
      'TouchHelper strokes, pen styles, colors, pen-up refresh';

  @override
  String get moduleWebViewTitle => 'E-ink WebView';

  @override
  String get moduleWebViewSubtitle =>
      'WebView contrast optimization, writing on web pages';

  @override
  String get modulePowerTitle => 'Power & screen saver';

  @override
  String get modulePowerSubtitle => 'WakeLock, Daydream screen saver service';

  @override
  String get moduleAdvancedTitle => 'Advanced SDK';

  @override
  String get moduleAdvancedSubtitle =>
      'High-level device/network/front-light APIs, advanced EPD refresh, screen saver settings';

  @override
  String get moduleUnsupported => 'Not supported on this device';

  @override
  String readDeviceInfoFailed(Object error) {
    return 'Failed to read device information: $error';
  }

  @override
  String get readingDeviceInfo => 'Reading device information…';

  @override
  String get deviceSection => 'Device';

  @override
  String get brand => 'Brand';

  @override
  String get manufacturer => 'Manufacturer';

  @override
  String get model => 'Model';

  @override
  String get deviceCodename => 'Device codename';

  @override
  String get product => 'Product';

  @override
  String get osVersion => 'OS version';

  @override
  String get appPackage => 'App package';

  @override
  String get storageSection => 'Storage';

  @override
  String get externalStorage => 'External storage';

  @override
  String get storageState => 'Storage state';

  @override
  String get sdCardPath => 'SD card path';

  @override
  String get firmwareSection => 'Firmware';

  @override
  String get firmwareHint => 'Read firmware information';

  @override
  String get readFirmwareInfo => 'Read firmware information';

  @override
  String get readSuccess => 'Read succeeded';

  @override
  String get deviceStatusSection => 'Device status (SDK)';

  @override
  String get deviceStatusHint =>
      'Serial number / CPU ID / battery / screen state';

  @override
  String get readStatus => 'Read status';

  @override
  String get readDone => 'Read';

  @override
  String get serialNumber => 'Serial number';

  @override
  String get batteryLevel => 'Battery level';

  @override
  String get interacting => 'Interacting';

  @override
  String get refreshTestArea => 'Refresh test area';

  @override
  String get refreshTestHint =>
      'Change the number below and run a partial refresh to observe the e-ink effect';

  @override
  String get partialRefresh => 'Partial refresh';

  @override
  String get regalPartialRefresh => 'Regal partial refresh';

  @override
  String get fullGc => 'Full GC';

  @override
  String get applyRefreshPreset => 'Apply refresh preset';

  @override
  String currentMode(Object mode) {
    return 'Current: $mode';
  }

  @override
  String get applyAppScope => 'Apply app refresh mode';

  @override
  String get appScopeHint => 'Maps to EpdController.applyAppScopeUpdate';

  @override
  String get refreshStrategy => 'Refresh strategy';

  @override
  String get gcIntervalHint =>
      'GC interval (full refresh after every N partial refreshes)';

  @override
  String get animationFastMode => 'Animation fast mode';

  @override
  String get animationFastHint =>
      'Use a faster refresh strategy while entering/leaving animations';

  @override
  String get transientUpdate => 'Apply transient fast refresh';

  @override
  String get transientUpdateHint =>
      'applyTransientUpdate(ANIMATION_X) / clearTransientUpdate are separate from app-level refresh modes';

  @override
  String get globalHighContrast => 'Global high contrast';

  @override
  String get globalHighContrastHint =>
      'BOOX global high contrast switch (supported on some models)';

  @override
  String get displayAdjustments => 'Display adjustments (1.3.7)';

  @override
  String get displayAdjustmentsHint =>
      'Dither / brightness / saturation / night mode / Regal+';

  @override
  String get dither => 'Dithering';

  @override
  String get displayBrightness => 'Display brightness';

  @override
  String get displaySaturation => 'Display saturation';

  @override
  String get nightModeClear => 'Night-mode clear';

  @override
  String get epdStatusSection => 'EPD status & metrics';

  @override
  String get epdStatusHint => 'Aggregate status / raw point transform matrix';

  @override
  String get regalSupport => 'Regal support';

  @override
  String get ctpPower => 'CTP power';

  @override
  String get gcInterval => 'GC interval';

  @override
  String get epdSize => 'EPD size';

  @override
  String readFrontLightFailed(Object error) {
    return 'Failed to read front-light state: $error';
  }

  @override
  String get frontLightType => 'Front-light type';

  @override
  String get singleFrontLight => 'Single front light';

  @override
  String get warmColdDual => 'Warm/cold dual channel';

  @override
  String get ctmMaster => 'CTM master';

  @override
  String get readingFrontLight => 'Reading front-light state…';

  @override
  String get frontLightUnreadable =>
      'Cannot read front-light state; check device support.';

  @override
  String get noWritePermission =>
      'System settings write permission is not granted; some front-light operations may not work.';

  @override
  String get grantWritePermission => 'Grant system settings write permission';

  @override
  String get allowInSystemSettings => 'Allow it in system settings';

  @override
  String get systemBrightnessPanel => 'System brightness panel';

  @override
  String get systemBrightnessPanelHint =>
      'Open the BOOX system brightness panel';

  @override
  String get openSystemBrightnessPanel => 'Open brightness panel';

  @override
  String get frontLightBrightness => 'Front-light brightness';

  @override
  String get warmLight => 'Warm light';

  @override
  String get coldLight => 'Cold light';

  @override
  String get ctmBrightness => 'CTM brightness';

  @override
  String get ctmTemperature => 'CTM temperature';

  @override
  String get turnOff => 'Turn off';

  @override
  String get turnOn => 'Turn on';

  @override
  String get fullScreen => 'Full screen';

  @override
  String get fullScreenHint => 'Toggle full screen for the current app';

  @override
  String get systemSettings => 'System settings';

  @override
  String get systemSettingsHint => 'Open BOOX system settings';

  @override
  String get noSystemSettingsComponent =>
      'BOOX system settings component (com.onyx) was not found; this feature only works on the system launcher.';

  @override
  String get networkSettings => 'Network settings';

  @override
  String get dateTime => 'Date & time';

  @override
  String get onyxLauncherModules => 'BOOX launcher modules';

  @override
  String get launcherModulesHint =>
      'Open library, store, notes and other launcher modules';

  @override
  String get noLauncherNotice =>
      'BOOX launcher (com.onyx.main.ui.MainActivity) was not found.\nMake sure this is a BOOX device and the launcher is enabled; third-party launchers do not support this feature.';

  @override
  String get openStorageDir => 'Open storage directory';

  @override
  String get openStorageHint => 'openModule(OPEN_STORAGE) accepts jumpPath';

  @override
  String get directoryPath => 'Directory path';

  @override
  String get open => 'Open';

  @override
  String get systemBroadcast => 'System integration broadcast (1.5.9)';

  @override
  String get systemBroadcastHint =>
      'Three-finger gesture / note split screen / library refresh / KCB data';

  @override
  String get threeFingerGesture => 'Three-finger gesture';

  @override
  String get noteSplitScreen => 'Note split screen';

  @override
  String get refreshLibrary => 'Refresh library';

  @override
  String get requestKcb => 'Request KCB';

  @override
  String get noteSubPage => 'Note subpage';

  @override
  String get noteSubPageHint =>
      'Use with the Notes module to open a specific subpage';

  @override
  String get needsLauncher => 'Requires the BOOX launcher component.';

  @override
  String get screenRotation => 'Screen rotation';

  @override
  String appRotation(Object degrees) {
    return 'App rotation: $degrees°';
  }

  @override
  String rotationApp(Object degrees) {
    return '$degrees° (app)';
  }

  @override
  String rotationSystem(Object degrees) {
    return '$degrees° (system)';
  }

  @override
  String get appOptimizeBroadcast => 'App optimization broadcast';

  @override
  String get appOptimizeHint =>
      'com.onyx.app.optimize.setting, BOOX private protocol';

  @override
  String get targetPackage => 'Target package';

  @override
  String get enableFullScreenOptimize => 'Enable full-screen optimization';

  @override
  String get disableFullScreenOptimize => 'Disable full-screen optimization';

  @override
  String get broadcastSent => 'Broadcast sent';

  @override
  String get systemStatusControl => 'System status & control';

  @override
  String get systemStatusControlHint =>
      'Rotation / status bar / volume panel / follow system rotation';

  @override
  String get hideStatusBar => 'Hide status bar';

  @override
  String get showStatusBar => 'Show status bar';

  @override
  String get volumePanel => 'Volume panel';

  @override
  String get followSystemRotation => 'Follow system rotation';

  @override
  String dictionaryQueryFailed(Object error) {
    return 'Dictionary query failed: $error';
  }

  @override
  String get dictStatusSuccess => 'Query succeeded';

  @override
  String get dictParamError => 'Invalid parameter';

  @override
  String get dictQueryFailed => 'Query failed';

  @override
  String get dictNoData => 'Query succeeded but no data';

  @override
  String get dictLoading => 'Loading';

  @override
  String get dictError => 'Query error (dictionary missing or exception)';

  @override
  String get dictUnknown => 'Unknown status';

  @override
  String get dictionaryQuery => 'Dictionary query';

  @override
  String get dictionaryHint =>
      'Calls DictionaryUtil.queryKeyWord; a BOOX dictionary must be installed';

  @override
  String get keyword => 'Keyword';

  @override
  String get keywordHint => 'Enter the word to look up';

  @override
  String get querying => 'Querying…';

  @override
  String get query => 'Query';

  @override
  String get noDefinition => '(No definition)';

  @override
  String get screenSaverSection => 'Screen saver / shutdown image / wallpaper';

  @override
  String get screenSaverHint =>
      'Set the system screen saver, shutdown image and wallpaper; an absolute image path is required';

  @override
  String get imagePath => 'Image path';

  @override
  String get setAsScreenSaver => 'Set as screen saver';

  @override
  String get setAsShutdownImage => 'Set as shutdown image';

  @override
  String get setAsWallpaper => 'Set as wallpaper';

  @override
  String get setOk => 'Applied';

  @override
  String get setFailed => 'Failed; check the log';

  @override
  String get readerSection => 'NeoReader';

  @override
  String get readerHint =>
      'Open a local book and query reading progress; com.onyx.kreader must be installed';

  @override
  String get bookPath => 'Book path';

  @override
  String get openBook => 'Open book';

  @override
  String get queryProgress => 'Query progress';

  @override
  String get restartReader => 'Restart reader';

  @override
  String get noReadingRecord => 'No reading record found';

  @override
  String progress(Object progress) {
    return 'Progress: $progress';
  }

  @override
  String get restartRequested => 'Restart of the reader process requested';

  @override
  String readingProgress(Object progress) {
    return 'Reading progress: $progress';
  }

  @override
  String readEacFailed(Object error) {
    return 'Failed to read EAC state: $error';
  }

  @override
  String get readingEac => 'Reading EAC state…';

  @override
  String get eacUnreadable =>
      'Cannot read EAC state; this device may not support it.';

  @override
  String get eacConfig => 'EAC configuration';

  @override
  String get eacConfigHint => 'State is queried again after a short delay';

  @override
  String get supportEac => 'Support EAC';

  @override
  String get supportEacHint =>
      'When off, app optimization settings are unavailable';

  @override
  String get enableEac => 'Enable EAC';

  @override
  String get enableEacHint => 'App-level EAC refresh optimization switch';

  @override
  String get eacRefreshConfig => 'EAC refresh configuration';

  @override
  String get eacRefreshConfigHint => 'For system version 3.2 and above';

  @override
  String get followSystemRotationEac => 'Follow system rotation';

  @override
  String get followSystemRotationEacHint =>
      'For system version 3.3.1 and above';

  @override
  String get readOnlyState => 'Read-only state';

  @override
  String get enabled => 'On';

  @override
  String get disabled => 'Off';

  @override
  String penActionFailedNotReady(Object label) {
    return '$label failed: the writing view is not ready';
  }

  @override
  String penActionFailed(Object error, Object label) {
    return '$label failed: $error';
  }

  @override
  String readMaxPressureFailed(Object error) {
    return 'Failed to read maximum touch pressure: $error';
  }

  @override
  String get writeStrokeFirst => 'Write a stroke first';

  @override
  String get computePoints => 'Compute stroke points';

  @override
  String pointCount(Object from, Object to) {
    return '$from → $to points';
  }

  @override
  String computedPoints(Object from, Object style, Object to) {
    return '$style: $from → $to points';
  }

  @override
  String get rdpFilter => 'RDP point filter';

  @override
  String rdpResult(Object from, Object to) {
    return 'RDP filter: $from → $to points';
  }

  @override
  String get touchHelperQuery => 'Query / configure TouchHelper';

  @override
  String penState(Object created, Object input, Object render) {
    return 'Created: $created, input: $input, render: $render; side-button eraser on';
  }

  @override
  String get enableMultiRegion => 'Enable multi-region writing';

  @override
  String get restoreFullRegion => 'Restore full-surface writing';

  @override
  String get multiRegionEnabled =>
      'Left/right writing regions and center exclusion zone enabled';

  @override
  String get fullRegionRestored => 'Full-surface writing restored';

  @override
  String get switchFingerState => 'Switch finger-writing state';

  @override
  String fingerState(Object state) {
    return 'Finger writing: $state';
  }

  @override
  String get clearScreen => 'Clear screen';

  @override
  String get screenCleared => 'Screen cleared; strokes and statistics reset';

  @override
  String get switchPenPipeline => 'Switch stroke pipeline';

  @override
  String get manualPipelineHint =>
      'Manual pipeline: the Onyx SDK app renderer takes over touch and native code draws strokes';

  @override
  String get touchHelperPipelineHint =>
      'Switched back to TouchHelper raw rendering';

  @override
  String get switchInput => 'Switch writing input';

  @override
  String get openPenSettings => 'Open writing settings';

  @override
  String get closePenSettings => 'Close writing settings';

  @override
  String penPageTitle(Object count) {
    return 'Low-latency writing (stylus active $count times)';
  }

  @override
  String penInputSuffix(Object enabled) {
    return ' · input $enabled';
  }

  @override
  String get tooltipSwitchPipeline =>
      'Switch back to TouchHelper / to manual stroke pipeline';

  @override
  String get tooltipBackToTouchHelper => 'Switch back to TouchHelper';

  @override
  String get tooltipSwitchToManual => 'Switch to manual stroke pipeline';

  @override
  String get tooltipComputePoints => 'Compute points of the latest stroke';

  @override
  String get tooltipRegion =>
      'Restore full-surface / enable multi-region writing';

  @override
  String get tooltipTouchHelper => 'Query / configure TouchHelper';

  @override
  String get tooltipFinger => 'Switch finger-writing state';

  @override
  String get tooltipForceRefresh => 'Force a full refresh (diagnostic)';

  @override
  String get tooltipPenSettings => 'Writing settings';

  @override
  String get fullScreenRefreshed => 'Full refresh done';

  @override
  String fullScreenRefreshFailed(Object error) {
    return 'Full refresh failed: $error';
  }

  @override
  String get manualPipelineBody =>
      'Manual pipeline: Onyx SDK app renderer; write with a stylus or injected touch trajectories';

  @override
  String get penWritingHint =>
      'Write with a stylus in this area (strokes drawn by the native SDK)';

  @override
  String get switchPenStyle => 'Switch pen style';

  @override
  String get penStyle => 'Pen style';

  @override
  String get setPenWidth => 'Set pen width';

  @override
  String get toolbar => 'Toolbar';

  @override
  String lastStrokePoints(Object count) {
    return ' · last stroke $count points';
  }

  @override
  String get eraserSuffix => ' (eraser)';

  @override
  String writingPoints(Object count) {
    return ' · writing $count points';
  }

  @override
  String strokePointStats(Object points, Object strokes) {
    return '$strokes strokes / $points points';
  }

  @override
  String get penWidth => 'Pen width';

  @override
  String get pauseWriting => 'Pause writing';

  @override
  String get resumeWriting => 'Resume writing';

  @override
  String get penSettingsTitle => 'Writing settings';

  @override
  String get penSettingsHint =>
      'Writing on e-ink only supports black; the options below affect latency, false touches and refresh strategy.';

  @override
  String get fingerTouchProtection => 'False-touch protection';

  @override
  String get fingerTouchProtectionHint =>
      'The SDK blocks finger writing instead of issuing a system-level touch exclusion region';

  @override
  String get setFingerTouchProtection => 'Set false-touch protection';

  @override
  String get autoPause => 'Auto-pause on system UI';

  @override
  String get autoPauseHint =>
      'Pause writing when the notification or status bar appears, resume when it closes';

  @override
  String get setAutoPause => 'Set auto-pause';

  @override
  String get systemRender => 'System direct rendering';

  @override
  String get systemRenderHint =>
      'On: lowest latency via device-level drawing; off: strokes drawn by this example';

  @override
  String get setSystemRender => 'Set direct rendering';

  @override
  String get fingerWriting => 'Finger writing';

  @override
  String get fingerWritingHint => 'Allow fingers as an input device';

  @override
  String get setFingerWriting => 'Set finger writing';

  @override
  String get moveEraser => 'Moving eraser';

  @override
  String get moveEraserHint =>
      'Hardware eraser erases the offscreen bitmap along its movement';

  @override
  String get setMoveEraser => 'Set moving eraser';

  @override
  String get regionMode => 'Writing region mode';

  @override
  String get setRegionMode => 'Set writing region mode';

  @override
  String get penUpRefresh => 'Pen-up partial refresh';

  @override
  String get penUpRefreshHint =>
      'Partially refresh the stroke area after pen-up';

  @override
  String get setPenUpRefresh => 'Set pen-up partial refresh';

  @override
  String get refreshInterval => 'Refresh interval';

  @override
  String get setRefreshInterval => 'Set pen-up refresh interval';

  @override
  String milliseconds(Object value) {
    return '$value ms';
  }

  @override
  String maxPressure(Object pressure) {
    return 'Maximum touch pressure: $pressure';
  }

  @override
  String receivedErasePoints(Object count) {
    return 'Received $count erase points';
  }

  @override
  String receivedStrokePoints(Object count) {
    return 'Received $count stroke points';
  }

  @override
  String get webExitRequested => 'Web page requested to exit writing mode';

  @override
  String get noBackPage => 'No page to go back to';

  @override
  String get back => 'Back';

  @override
  String get load => 'Load';

  @override
  String get url => 'URL';

  @override
  String get webContrast => 'E-ink contrast optimization';

  @override
  String get webContrastHint =>
      'EpdController.setWebViewContrastOptimize (disabled automatically while writing)';

  @override
  String get webPenWriting => 'Writing on web pages';

  @override
  String webStrokeStats(Object count) {
    return 'TouchHelper.create(WebView), $count stroke segments';
  }

  @override
  String webEraserStats(Object count) {
    return ' ($count eraser segments)';
  }

  @override
  String get powerTitle => 'Power & screen saver';

  @override
  String get wakeLockHint =>
      'Prevent the device from going idle during long tasks';

  @override
  String get holdWakeLock => 'Hold WakeLock';

  @override
  String get releaseImmediately => 'Release immediately when turned off';

  @override
  String wakeLockTimed(Object seconds) {
    return 'Hold for $seconds seconds';
  }

  @override
  String wakeLockHeld(Object seconds) {
    return 'Held for $seconds seconds';
  }

  @override
  String get unlimited => 'Unlimited';

  @override
  String get forceRelease => 'Force release';

  @override
  String get dreamService => 'BOOX screen saver service';

  @override
  String get dreamServiceHint =>
      'OnyxDreamService is registered with the plugin';

  @override
  String get dreamInstructions =>
      'Open Settings → Screen saver / Daydream and select this app to enable it.\n\nService features:\n• Non-interactive, full screen, periodically refreshes text at random positions\n• Holds WakeLock via WakeLockHolder while refreshing\n• Wakes the device with AlarmManager\n• Delays entry into Doze to reduce power use\n\nTo remove the service, delete this from the host Manifest:\n<service tools:node=\"remove\" android:name=\"...\" />';

  @override
  String readAdvancedFailed(Object error) {
    return 'Failed to read advanced state: $error';
  }

  @override
  String get advancedTitle => 'Advanced SDK';

  @override
  String get readingAdvanced => 'Reading advanced SDK state…';

  @override
  String get hardwareSection => 'Hardware & active stylus';

  @override
  String get hardwareHint => 'Read-only state from BaseDevice';

  @override
  String get wifiBluetooth => 'WiFi / Bluetooth';

  @override
  String get stylusSupport => 'Active stylus support';

  @override
  String get stylusBattery => 'Stylus battery';

  @override
  String get stylusHaptic => 'Stylus haptics';

  @override
  String get wirelessCharging => 'Wireless charging';

  @override
  String get powerSave => 'Power saving';

  @override
  String get tfUsbStorage => 'TF / USB storage';

  @override
  String get ipAddress => 'IP address';

  @override
  String get shutdownTimeout => 'Shutdown / standby timeout';

  @override
  String get networkSection => 'Network status';

  @override
  String get networkHint => 'SSID may require Android location permission';

  @override
  String get networkConnected => 'Network connected';

  @override
  String get wifiConnected => 'WiFi connected';

  @override
  String get signalRate => 'Signal / rate';

  @override
  String get enableWifi => 'Enable WiFi';

  @override
  String get wifiEnabledRequest => 'Enable requested';

  @override
  String get disableWifi => 'Disable WiFi';

  @override
  String get wifiDisabledRequest => 'Disable requested';

  @override
  String get frontLightAdvanced => 'Front-light high-level info';

  @override
  String get frontLightAdvancedHint =>
      'Ranges, natural light and warm/cold light from FrontLightController';

  @override
  String get brightnessRange => 'Brightness range / current';

  @override
  String get levelRange => 'Level range';

  @override
  String get warmCold => 'Warm / cold light';

  @override
  String get warmColdConfig => 'Warm / cold config values';

  @override
  String get naturalLightPlus => 'Natural light +1';

  @override
  String get naturalLightMinus => 'Natural light -1';

  @override
  String get increased => 'Increased';

  @override
  String get decreased => 'Decreased';

  @override
  String get deviceRejected => 'Device did not accept';

  @override
  String get epdAdvanced => 'Advanced EPD refresh';

  @override
  String systemAppMode(Object modes) {
    return 'System/app refresh modes: $modes';
  }

  @override
  String get fastScheme => 'Fast scheme';

  @override
  String get applied => 'Applied';

  @override
  String get gcRefresh => 'GC interval refresh';

  @override
  String get refreshed => 'Refreshed';

  @override
  String get regalGcRefresh => 'Regal GC refresh';

  @override
  String get resetEpd => 'Reset EPD';

  @override
  String get resetDone => 'Reset';

  @override
  String get closePenStyle => 'Close pen style';

  @override
  String get closed => 'Closed';

  @override
  String get resetUpdateList => 'Reset update list';

  @override
  String get resetListDone => 'Reset';

  @override
  String get systemCapabilities => 'System capabilities';

  @override
  String get systemInversion => 'Global inversion';

  @override
  String get systemInversionHint =>
      'SystemInversionState; some firmware may ignore it';

  @override
  String get checkFirmware => 'Check firmware online';

  @override
  String firmwareUpdateAvailable(Object version) {
    return 'Update available: $version';
  }

  @override
  String noUpdate(Object version) {
    return 'No update: $version';
  }

  @override
  String get wifiLowPowerTimeout => 'WiFi low-power timeout';

  @override
  String get screenSaverConfig => 'Screen saver configuration';

  @override
  String get screenSaverConfigHint =>
      'Current configuration from ScreenSaverManager';

  @override
  String get name => 'Name';

  @override
  String get dirFormat => 'Directory / format';

  @override
  String get startIndex => 'Start index';

  @override
  String get rotationAngle => 'Rotation angle';

  @override
  String get grayscale => 'Grayscale conversion';

  @override
  String get resolution => 'Resolution';
}
