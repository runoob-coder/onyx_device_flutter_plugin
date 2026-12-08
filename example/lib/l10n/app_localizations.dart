import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Onyx Device Plugin'**
  String get appTitle;

  /// No description provided for @clearResult.
  ///
  /// In en, this message translates to:
  /// **'Clear result'**
  String get clearResult;

  /// No description provided for @switchOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get switchOn;

  /// No description provided for @switchOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get switchOff;

  /// No description provided for @actionRunning.
  ///
  /// In en, this message translates to:
  /// **'{label} (running…)'**
  String actionRunning(Object label);

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'{label} failed: {error}'**
  String actionFailed(Object error, Object label);

  /// No description provided for @actionSucceeded.
  ///
  /// In en, this message translates to:
  /// **'{label} succeeded'**
  String actionSucceeded(Object label);

  /// No description provided for @actionResult.
  ///
  /// In en, this message translates to:
  /// **'{label}: {message}'**
  String actionResult(Object label, Object message);

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @unsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get unsupported;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @capabilityOnyxDevice.
  ///
  /// In en, this message translates to:
  /// **'Onyx device'**
  String get capabilityOnyxDevice;

  /// No description provided for @capabilityEpd.
  ///
  /// In en, this message translates to:
  /// **'E-ink refresh'**
  String get capabilityEpd;

  /// No description provided for @capabilityPen.
  ///
  /// In en, this message translates to:
  /// **'Stylus'**
  String get capabilityPen;

  /// No description provided for @capabilityFrontLight.
  ///
  /// In en, this message translates to:
  /// **'Front light'**
  String get capabilityFrontLight;

  /// No description provided for @capabilityWarmAndColdLight.
  ///
  /// In en, this message translates to:
  /// **'Warm/cold light'**
  String get capabilityWarmAndColdLight;

  /// No description provided for @capabilityEac.
  ///
  /// In en, this message translates to:
  /// **'EAC'**
  String get capabilityEac;

  /// No description provided for @capabilityHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get capabilityHighContrast;

  /// No description provided for @capabilityWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get capabilityWallpaper;

  /// No description provided for @capabilityShutdownImage.
  ///
  /// In en, this message translates to:
  /// **'Shutdown image'**
  String get capabilityShutdownImage;

  /// No description provided for @capabilityReader.
  ///
  /// In en, this message translates to:
  /// **'NeoReader'**
  String get capabilityReader;

  /// No description provided for @capabilitySystemLauncher.
  ///
  /// In en, this message translates to:
  /// **'System launcher'**
  String get capabilitySystemLauncher;

  /// No description provided for @capabilitySettingsComponent.
  ///
  /// In en, this message translates to:
  /// **'System settings component'**
  String get capabilitySettingsComponent;

  /// No description provided for @recheckCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Recheck capabilities'**
  String get recheckCapabilities;

  /// No description provided for @deviceOverview.
  ///
  /// In en, this message translates to:
  /// **'Device overview'**
  String get deviceOverview;

  /// No description provided for @functionModules.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get functionModules;

  /// No description provided for @modulesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{available} / {total} available'**
  String modulesAvailable(Object available, Object total);

  /// No description provided for @capabilitiesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{available}/{total} available'**
  String capabilitiesAvailable(Object available, Object total);

  /// No description provided for @capabilitiesSupported.
  ///
  /// In en, this message translates to:
  /// **'{supported} / {total} capabilities supported'**
  String capabilitiesSupported(Object supported, Object total);

  /// No description provided for @demoTips.
  ///
  /// In en, this message translates to:
  /// **'Demo tips'**
  String get demoTips;

  /// No description provided for @demoTipsHint.
  ///
  /// In en, this message translates to:
  /// **'Quickly locate usable capabilities on a real BOOX device'**
  String get demoTipsHint;

  /// No description provided for @tipResultBar.
  ///
  /// In en, this message translates to:
  /// **'Tap a button to run a plugin call; failures include the native code / message.'**
  String get tipResultBar;

  /// No description provided for @tipEac.
  ///
  /// In en, this message translates to:
  /// **'EAC, CTM and system setting writes need a system signature or adb authorization; ordinary devices return a permission error.'**
  String get tipEac;

  /// No description provided for @tipPenWebView.
  ///
  /// In en, this message translates to:
  /// **'The stylus and e-ink WebView use AndroidView and only work on Android devices.'**
  String get tipPenWebView;

  /// No description provided for @tipPlatformView.
  ///
  /// In en, this message translates to:
  /// **'See \"Device testing guide\" in the README for manual PlatformView stroke verification.'**
  String get tipPlatformView;

  /// No description provided for @probeFailed.
  ///
  /// In en, this message translates to:
  /// **'Capability probe failed: {error}\nModules can still be opened; calls return the specific reason.'**
  String probeFailed(Object error);

  /// No description provided for @probingCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Detecting device capabilities…'**
  String get probingCapabilities;

  /// No description provided for @unsupportedDeviceNotice.
  ///
  /// In en, this message translates to:
  /// **'This device is not recognized as a BOOX device: system-dependent modules are marked unavailable but can still be opened to see the returned error.'**
  String get unsupportedDeviceNotice;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View capability details'**
  String get viewDetails;

  /// No description provided for @hideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide capability details'**
  String get hideDetails;

  /// No description provided for @supported.
  ///
  /// In en, this message translates to:
  /// **'Supported'**
  String get supported;

  /// No description provided for @notSupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get notSupported;

  /// No description provided for @systemLauncherUnavailable.
  ///
  /// In en, this message translates to:
  /// **'System launcher unavailable'**
  String get systemLauncherUnavailable;

  /// No description provided for @moduleDeviceInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Device information'**
  String get moduleDeviceInfoTitle;

  /// No description provided for @moduleDeviceInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Model, OS version, storage paths, firmware information'**
  String get moduleDeviceInfoSubtitle;

  /// No description provided for @moduleEpdTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen refresh'**
  String get moduleEpdTitle;

  /// No description provided for @moduleEpdSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Partial/full refresh, refresh presets, app refresh modes'**
  String get moduleEpdSubtitle;

  /// No description provided for @moduleFrontLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Front light & color temperature'**
  String get moduleFrontLightTitle;

  /// No description provided for @moduleFrontLightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Single front light, warm/cold light, CTM brightness and temperature'**
  String get moduleFrontLightSubtitle;

  /// No description provided for @moduleSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'System integration'**
  String get moduleSystemTitle;

  /// No description provided for @moduleSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full screen, settings, launcher modules, rotation'**
  String get moduleSystemSubtitle;

  /// No description provided for @moduleContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Content & reading'**
  String get moduleContentTitle;

  /// No description provided for @moduleContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dictionary, screen saver/shutdown image/wallpaper, NeoReader'**
  String get moduleContentSubtitle;

  /// No description provided for @moduleEacTitle.
  ///
  /// In en, this message translates to:
  /// **'EAC optimization'**
  String get moduleEacTitle;

  /// No description provided for @moduleEacSubtitle.
  ///
  /// In en, this message translates to:
  /// **'EAC switches, refresh settings, follow system rotation'**
  String get moduleEacSubtitle;

  /// No description provided for @modulePenTitle.
  ///
  /// In en, this message translates to:
  /// **'Low-latency writing'**
  String get modulePenTitle;

  /// No description provided for @modulePenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'TouchHelper strokes, pen styles, colors, pen-up refresh'**
  String get modulePenSubtitle;

  /// No description provided for @moduleWebViewTitle.
  ///
  /// In en, this message translates to:
  /// **'E-ink WebView'**
  String get moduleWebViewTitle;

  /// No description provided for @moduleWebViewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'WebView contrast optimization, writing on web pages'**
  String get moduleWebViewSubtitle;

  /// No description provided for @modulePowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Power & screen saver'**
  String get modulePowerTitle;

  /// No description provided for @modulePowerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'WakeLock, Daydream screen saver service'**
  String get modulePowerSubtitle;

  /// No description provided for @moduleAdvancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced SDK'**
  String get moduleAdvancedTitle;

  /// No description provided for @moduleAdvancedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'High-level device/network/front-light APIs, advanced EPD refresh, screen saver settings'**
  String get moduleAdvancedSubtitle;

  /// No description provided for @moduleUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this device'**
  String get moduleUnsupported;

  /// No description provided for @readDeviceInfoFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read device information: {error}'**
  String readDeviceInfoFailed(Object error);

  /// No description provided for @readingDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Reading device information…'**
  String get readingDeviceInfo;

  /// No description provided for @deviceSection.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceSection;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @manufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get manufacturer;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @deviceCodename.
  ///
  /// In en, this message translates to:
  /// **'Device codename'**
  String get deviceCodename;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @osVersion.
  ///
  /// In en, this message translates to:
  /// **'OS version'**
  String get osVersion;

  /// No description provided for @appPackage.
  ///
  /// In en, this message translates to:
  /// **'App package'**
  String get appPackage;

  /// No description provided for @storageSection.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageSection;

  /// No description provided for @externalStorage.
  ///
  /// In en, this message translates to:
  /// **'External storage'**
  String get externalStorage;

  /// No description provided for @storageState.
  ///
  /// In en, this message translates to:
  /// **'Storage state'**
  String get storageState;

  /// No description provided for @sdCardPath.
  ///
  /// In en, this message translates to:
  /// **'SD card path'**
  String get sdCardPath;

  /// No description provided for @firmwareSection.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get firmwareSection;

  /// No description provided for @firmwareHint.
  ///
  /// In en, this message translates to:
  /// **'Read firmware information'**
  String get firmwareHint;

  /// No description provided for @readFirmwareInfo.
  ///
  /// In en, this message translates to:
  /// **'Read firmware information'**
  String get readFirmwareInfo;

  /// No description provided for @readSuccess.
  ///
  /// In en, this message translates to:
  /// **'Read succeeded'**
  String get readSuccess;

  /// No description provided for @deviceStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Device status (SDK)'**
  String get deviceStatusSection;

  /// No description provided for @deviceStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Serial number / CPU ID / battery / screen state'**
  String get deviceStatusHint;

  /// No description provided for @readStatus.
  ///
  /// In en, this message translates to:
  /// **'Read status'**
  String get readStatus;

  /// No description provided for @readDone.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readDone;

  /// No description provided for @serialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get serialNumber;

  /// No description provided for @batteryLevel.
  ///
  /// In en, this message translates to:
  /// **'Battery level'**
  String get batteryLevel;

  /// No description provided for @interacting.
  ///
  /// In en, this message translates to:
  /// **'Interacting'**
  String get interacting;

  /// No description provided for @refreshTestArea.
  ///
  /// In en, this message translates to:
  /// **'Refresh test area'**
  String get refreshTestArea;

  /// No description provided for @refreshTestHint.
  ///
  /// In en, this message translates to:
  /// **'Change the number below and run a partial refresh to observe the e-ink effect'**
  String get refreshTestHint;

  /// No description provided for @partialRefresh.
  ///
  /// In en, this message translates to:
  /// **'Partial refresh'**
  String get partialRefresh;

  /// No description provided for @regalPartialRefresh.
  ///
  /// In en, this message translates to:
  /// **'Regal partial refresh'**
  String get regalPartialRefresh;

  /// No description provided for @fullGc.
  ///
  /// In en, this message translates to:
  /// **'Full GC'**
  String get fullGc;

  /// No description provided for @applyRefreshPreset.
  ///
  /// In en, this message translates to:
  /// **'Apply refresh preset'**
  String get applyRefreshPreset;

  /// No description provided for @currentMode.
  ///
  /// In en, this message translates to:
  /// **'Current: {mode}'**
  String currentMode(Object mode);

  /// No description provided for @applyAppScope.
  ///
  /// In en, this message translates to:
  /// **'Apply app refresh mode'**
  String get applyAppScope;

  /// No description provided for @appScopeHint.
  ///
  /// In en, this message translates to:
  /// **'Maps to EpdController.applyAppScopeUpdate'**
  String get appScopeHint;

  /// No description provided for @refreshStrategy.
  ///
  /// In en, this message translates to:
  /// **'Refresh strategy'**
  String get refreshStrategy;

  /// No description provided for @gcIntervalHint.
  ///
  /// In en, this message translates to:
  /// **'GC interval (full refresh after every N partial refreshes)'**
  String get gcIntervalHint;

  /// No description provided for @animationFastMode.
  ///
  /// In en, this message translates to:
  /// **'Animation fast mode'**
  String get animationFastMode;

  /// No description provided for @animationFastHint.
  ///
  /// In en, this message translates to:
  /// **'Use a faster refresh strategy while entering/leaving animations'**
  String get animationFastHint;

  /// No description provided for @transientUpdate.
  ///
  /// In en, this message translates to:
  /// **'Apply transient fast refresh'**
  String get transientUpdate;

  /// No description provided for @transientUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'applyTransientUpdate(ANIMATION_X) / clearTransientUpdate are separate from app-level refresh modes'**
  String get transientUpdateHint;

  /// No description provided for @globalHighContrast.
  ///
  /// In en, this message translates to:
  /// **'Global high contrast'**
  String get globalHighContrast;

  /// No description provided for @globalHighContrastHint.
  ///
  /// In en, this message translates to:
  /// **'BOOX global high contrast switch (supported on some models)'**
  String get globalHighContrastHint;

  /// No description provided for @displayAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Display adjustments (1.3.7)'**
  String get displayAdjustments;

  /// No description provided for @displayAdjustmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Dither / brightness / saturation / night mode / Regal+'**
  String get displayAdjustmentsHint;

  /// No description provided for @dither.
  ///
  /// In en, this message translates to:
  /// **'Dithering'**
  String get dither;

  /// No description provided for @displayBrightness.
  ///
  /// In en, this message translates to:
  /// **'Display brightness'**
  String get displayBrightness;

  /// No description provided for @displaySaturation.
  ///
  /// In en, this message translates to:
  /// **'Display saturation'**
  String get displaySaturation;

  /// No description provided for @nightModeClear.
  ///
  /// In en, this message translates to:
  /// **'Night-mode clear'**
  String get nightModeClear;

  /// No description provided for @epdStatusSection.
  ///
  /// In en, this message translates to:
  /// **'EPD status & metrics'**
  String get epdStatusSection;

  /// No description provided for @epdStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Aggregate status / raw point transform matrix'**
  String get epdStatusHint;

  /// No description provided for @regalSupport.
  ///
  /// In en, this message translates to:
  /// **'Regal support'**
  String get regalSupport;

  /// No description provided for @ctpPower.
  ///
  /// In en, this message translates to:
  /// **'CTP power'**
  String get ctpPower;

  /// No description provided for @gcInterval.
  ///
  /// In en, this message translates to:
  /// **'GC interval'**
  String get gcInterval;

  /// No description provided for @epdSize.
  ///
  /// In en, this message translates to:
  /// **'EPD size'**
  String get epdSize;

  /// No description provided for @readFrontLightFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read front-light state: {error}'**
  String readFrontLightFailed(Object error);

  /// No description provided for @frontLightType.
  ///
  /// In en, this message translates to:
  /// **'Front-light type'**
  String get frontLightType;

  /// No description provided for @singleFrontLight.
  ///
  /// In en, this message translates to:
  /// **'Single front light'**
  String get singleFrontLight;

  /// No description provided for @warmColdDual.
  ///
  /// In en, this message translates to:
  /// **'Warm/cold dual channel'**
  String get warmColdDual;

  /// No description provided for @ctmMaster.
  ///
  /// In en, this message translates to:
  /// **'CTM master'**
  String get ctmMaster;

  /// No description provided for @readingFrontLight.
  ///
  /// In en, this message translates to:
  /// **'Reading front-light state…'**
  String get readingFrontLight;

  /// No description provided for @frontLightUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Cannot read front-light state; check device support.'**
  String get frontLightUnreadable;

  /// No description provided for @noWritePermission.
  ///
  /// In en, this message translates to:
  /// **'System settings write permission is not granted; some front-light operations may not work.'**
  String get noWritePermission;

  /// No description provided for @grantWritePermission.
  ///
  /// In en, this message translates to:
  /// **'Grant system settings write permission'**
  String get grantWritePermission;

  /// No description provided for @allowInSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'Allow it in system settings'**
  String get allowInSystemSettings;

  /// No description provided for @systemBrightnessPanel.
  ///
  /// In en, this message translates to:
  /// **'System brightness panel'**
  String get systemBrightnessPanel;

  /// No description provided for @systemBrightnessPanelHint.
  ///
  /// In en, this message translates to:
  /// **'Open the BOOX system brightness panel'**
  String get systemBrightnessPanelHint;

  /// No description provided for @openSystemBrightnessPanel.
  ///
  /// In en, this message translates to:
  /// **'Open brightness panel'**
  String get openSystemBrightnessPanel;

  /// No description provided for @frontLightBrightness.
  ///
  /// In en, this message translates to:
  /// **'Front-light brightness'**
  String get frontLightBrightness;

  /// No description provided for @warmLight.
  ///
  /// In en, this message translates to:
  /// **'Warm light'**
  String get warmLight;

  /// No description provided for @coldLight.
  ///
  /// In en, this message translates to:
  /// **'Cold light'**
  String get coldLight;

  /// No description provided for @ctmBrightness.
  ///
  /// In en, this message translates to:
  /// **'CTM brightness'**
  String get ctmBrightness;

  /// No description provided for @ctmTemperature.
  ///
  /// In en, this message translates to:
  /// **'CTM temperature'**
  String get ctmTemperature;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get fullScreen;

  /// No description provided for @fullScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Toggle full screen for the current app'**
  String get fullScreenHint;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get systemSettings;

  /// No description provided for @systemSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Open BOOX system settings'**
  String get systemSettingsHint;

  /// No description provided for @noSystemSettingsComponent.
  ///
  /// In en, this message translates to:
  /// **'BOOX system settings component (com.onyx) was not found; this feature only works on the system launcher.'**
  String get noSystemSettingsComponent;

  /// No description provided for @networkSettings.
  ///
  /// In en, this message translates to:
  /// **'Network settings'**
  String get networkSettings;

  /// No description provided for @dateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get dateTime;

  /// No description provided for @onyxLauncherModules.
  ///
  /// In en, this message translates to:
  /// **'BOOX launcher modules'**
  String get onyxLauncherModules;

  /// No description provided for @launcherModulesHint.
  ///
  /// In en, this message translates to:
  /// **'Open library, store, notes and other launcher modules'**
  String get launcherModulesHint;

  /// No description provided for @noLauncherNotice.
  ///
  /// In en, this message translates to:
  /// **'BOOX launcher (com.onyx.main.ui.MainActivity) was not found.\nMake sure this is a BOOX device and the launcher is enabled; third-party launchers do not support this feature.'**
  String get noLauncherNotice;

  /// No description provided for @openStorageDir.
  ///
  /// In en, this message translates to:
  /// **'Open storage directory'**
  String get openStorageDir;

  /// No description provided for @openStorageHint.
  ///
  /// In en, this message translates to:
  /// **'openModule(OPEN_STORAGE) accepts jumpPath'**
  String get openStorageHint;

  /// No description provided for @directoryPath.
  ///
  /// In en, this message translates to:
  /// **'Directory path'**
  String get directoryPath;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @systemBroadcast.
  ///
  /// In en, this message translates to:
  /// **'System integration broadcast (1.5.9)'**
  String get systemBroadcast;

  /// No description provided for @systemBroadcastHint.
  ///
  /// In en, this message translates to:
  /// **'Three-finger gesture / note split screen / library refresh / KCB data'**
  String get systemBroadcastHint;

  /// No description provided for @threeFingerGesture.
  ///
  /// In en, this message translates to:
  /// **'Three-finger gesture'**
  String get threeFingerGesture;

  /// No description provided for @noteSplitScreen.
  ///
  /// In en, this message translates to:
  /// **'Note split screen'**
  String get noteSplitScreen;

  /// No description provided for @refreshLibrary.
  ///
  /// In en, this message translates to:
  /// **'Refresh library'**
  String get refreshLibrary;

  /// No description provided for @requestKcb.
  ///
  /// In en, this message translates to:
  /// **'Request KCB'**
  String get requestKcb;

  /// No description provided for @noteSubPage.
  ///
  /// In en, this message translates to:
  /// **'Note subpage'**
  String get noteSubPage;

  /// No description provided for @noteSubPageHint.
  ///
  /// In en, this message translates to:
  /// **'Use with the Notes module to open a specific subpage'**
  String get noteSubPageHint;

  /// No description provided for @needsLauncher.
  ///
  /// In en, this message translates to:
  /// **'Requires the BOOX launcher component.'**
  String get needsLauncher;

  /// No description provided for @screenRotation.
  ///
  /// In en, this message translates to:
  /// **'Screen rotation'**
  String get screenRotation;

  /// No description provided for @appRotation.
  ///
  /// In en, this message translates to:
  /// **'App rotation: {degrees}°'**
  String appRotation(Object degrees);

  /// No description provided for @rotationApp.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° (app)'**
  String rotationApp(Object degrees);

  /// No description provided for @rotationSystem.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° (system)'**
  String rotationSystem(Object degrees);

  /// No description provided for @appOptimizeBroadcast.
  ///
  /// In en, this message translates to:
  /// **'App optimization broadcast'**
  String get appOptimizeBroadcast;

  /// No description provided for @appOptimizeHint.
  ///
  /// In en, this message translates to:
  /// **'com.onyx.app.optimize.setting, BOOX private protocol'**
  String get appOptimizeHint;

  /// No description provided for @targetPackage.
  ///
  /// In en, this message translates to:
  /// **'Target package'**
  String get targetPackage;

  /// No description provided for @enableFullScreenOptimize.
  ///
  /// In en, this message translates to:
  /// **'Enable full-screen optimization'**
  String get enableFullScreenOptimize;

  /// No description provided for @disableFullScreenOptimize.
  ///
  /// In en, this message translates to:
  /// **'Disable full-screen optimization'**
  String get disableFullScreenOptimize;

  /// No description provided for @broadcastSent.
  ///
  /// In en, this message translates to:
  /// **'Broadcast sent'**
  String get broadcastSent;

  /// No description provided for @systemStatusControl.
  ///
  /// In en, this message translates to:
  /// **'System status & control'**
  String get systemStatusControl;

  /// No description provided for @systemStatusControlHint.
  ///
  /// In en, this message translates to:
  /// **'Rotation / status bar / volume panel / follow system rotation'**
  String get systemStatusControlHint;

  /// No description provided for @hideStatusBar.
  ///
  /// In en, this message translates to:
  /// **'Hide status bar'**
  String get hideStatusBar;

  /// No description provided for @showStatusBar.
  ///
  /// In en, this message translates to:
  /// **'Show status bar'**
  String get showStatusBar;

  /// No description provided for @volumePanel.
  ///
  /// In en, this message translates to:
  /// **'Volume panel'**
  String get volumePanel;

  /// No description provided for @followSystemRotation.
  ///
  /// In en, this message translates to:
  /// **'Follow system rotation'**
  String get followSystemRotation;

  /// No description provided for @dictionaryQueryFailed.
  ///
  /// In en, this message translates to:
  /// **'Dictionary query failed: {error}'**
  String dictionaryQueryFailed(Object error);

  /// No description provided for @dictStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Query succeeded'**
  String get dictStatusSuccess;

  /// No description provided for @dictParamError.
  ///
  /// In en, this message translates to:
  /// **'Invalid parameter'**
  String get dictParamError;

  /// No description provided for @dictQueryFailed.
  ///
  /// In en, this message translates to:
  /// **'Query failed'**
  String get dictQueryFailed;

  /// No description provided for @dictNoData.
  ///
  /// In en, this message translates to:
  /// **'Query succeeded but no data'**
  String get dictNoData;

  /// No description provided for @dictLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get dictLoading;

  /// No description provided for @dictError.
  ///
  /// In en, this message translates to:
  /// **'Query error (dictionary missing or exception)'**
  String get dictError;

  /// No description provided for @dictUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get dictUnknown;

  /// No description provided for @dictionaryQuery.
  ///
  /// In en, this message translates to:
  /// **'Dictionary query'**
  String get dictionaryQuery;

  /// No description provided for @dictionaryHint.
  ///
  /// In en, this message translates to:
  /// **'Calls DictionaryUtil.queryKeyWord; a BOOX dictionary must be installed'**
  String get dictionaryHint;

  /// No description provided for @keyword.
  ///
  /// In en, this message translates to:
  /// **'Keyword'**
  String get keyword;

  /// No description provided for @keywordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the word to look up'**
  String get keywordHint;

  /// No description provided for @querying.
  ///
  /// In en, this message translates to:
  /// **'Querying…'**
  String get querying;

  /// No description provided for @query.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get query;

  /// No description provided for @noDefinition.
  ///
  /// In en, this message translates to:
  /// **'(No definition)'**
  String get noDefinition;

  /// No description provided for @screenSaverSection.
  ///
  /// In en, this message translates to:
  /// **'Screen saver / shutdown image / wallpaper'**
  String get screenSaverSection;

  /// No description provided for @screenSaverHint.
  ///
  /// In en, this message translates to:
  /// **'Set the system screen saver, shutdown image and wallpaper; an absolute image path is required'**
  String get screenSaverHint;

  /// No description provided for @imagePath.
  ///
  /// In en, this message translates to:
  /// **'Image path'**
  String get imagePath;

  /// No description provided for @setAsScreenSaver.
  ///
  /// In en, this message translates to:
  /// **'Set as screen saver'**
  String get setAsScreenSaver;

  /// No description provided for @setAsShutdownImage.
  ///
  /// In en, this message translates to:
  /// **'Set as shutdown image'**
  String get setAsShutdownImage;

  /// No description provided for @setAsWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Set as wallpaper'**
  String get setAsWallpaper;

  /// No description provided for @setOk.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get setOk;

  /// No description provided for @setFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed; check the log'**
  String get setFailed;

  /// No description provided for @readerSection.
  ///
  /// In en, this message translates to:
  /// **'NeoReader'**
  String get readerSection;

  /// No description provided for @readerHint.
  ///
  /// In en, this message translates to:
  /// **'Open a local book and query reading progress; com.onyx.kreader must be installed'**
  String get readerHint;

  /// No description provided for @bookPath.
  ///
  /// In en, this message translates to:
  /// **'Book path'**
  String get bookPath;

  /// No description provided for @openBook.
  ///
  /// In en, this message translates to:
  /// **'Open book'**
  String get openBook;

  /// No description provided for @queryProgress.
  ///
  /// In en, this message translates to:
  /// **'Query progress'**
  String get queryProgress;

  /// No description provided for @restartReader.
  ///
  /// In en, this message translates to:
  /// **'Restart reader'**
  String get restartReader;

  /// No description provided for @noReadingRecord.
  ///
  /// In en, this message translates to:
  /// **'No reading record found'**
  String get noReadingRecord;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress: {progress}'**
  String progress(Object progress);

  /// No description provided for @restartRequested.
  ///
  /// In en, this message translates to:
  /// **'Restart of the reader process requested'**
  String get restartRequested;

  /// No description provided for @readingProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading progress: {progress}'**
  String readingProgress(Object progress);

  /// No description provided for @readEacFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read EAC state: {error}'**
  String readEacFailed(Object error);

  /// No description provided for @readingEac.
  ///
  /// In en, this message translates to:
  /// **'Reading EAC state…'**
  String get readingEac;

  /// No description provided for @eacUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Cannot read EAC state; this device may not support it.'**
  String get eacUnreadable;

  /// No description provided for @eacConfig.
  ///
  /// In en, this message translates to:
  /// **'EAC configuration'**
  String get eacConfig;

  /// No description provided for @eacConfigHint.
  ///
  /// In en, this message translates to:
  /// **'State is queried again after a short delay'**
  String get eacConfigHint;

  /// No description provided for @supportEac.
  ///
  /// In en, this message translates to:
  /// **'Support EAC'**
  String get supportEac;

  /// No description provided for @supportEacHint.
  ///
  /// In en, this message translates to:
  /// **'When off, app optimization settings are unavailable'**
  String get supportEacHint;

  /// No description provided for @enableEac.
  ///
  /// In en, this message translates to:
  /// **'Enable EAC'**
  String get enableEac;

  /// No description provided for @enableEacHint.
  ///
  /// In en, this message translates to:
  /// **'App-level EAC refresh optimization switch'**
  String get enableEacHint;

  /// No description provided for @eacRefreshConfig.
  ///
  /// In en, this message translates to:
  /// **'EAC refresh configuration'**
  String get eacRefreshConfig;

  /// No description provided for @eacRefreshConfigHint.
  ///
  /// In en, this message translates to:
  /// **'For system version 3.2 and above'**
  String get eacRefreshConfigHint;

  /// No description provided for @followSystemRotationEac.
  ///
  /// In en, this message translates to:
  /// **'Follow system rotation'**
  String get followSystemRotationEac;

  /// No description provided for @followSystemRotationEacHint.
  ///
  /// In en, this message translates to:
  /// **'For system version 3.3.1 and above'**
  String get followSystemRotationEacHint;

  /// No description provided for @readOnlyState.
  ///
  /// In en, this message translates to:
  /// **'Read-only state'**
  String get readOnlyState;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get disabled;

  /// No description provided for @penActionFailedNotReady.
  ///
  /// In en, this message translates to:
  /// **'{label} failed: the writing view is not ready'**
  String penActionFailedNotReady(Object label);

  /// No description provided for @penActionFailed.
  ///
  /// In en, this message translates to:
  /// **'{label} failed: {error}'**
  String penActionFailed(Object error, Object label);

  /// No description provided for @readMaxPressureFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read maximum touch pressure: {error}'**
  String readMaxPressureFailed(Object error);

  /// No description provided for @writeStrokeFirst.
  ///
  /// In en, this message translates to:
  /// **'Write a stroke first'**
  String get writeStrokeFirst;

  /// No description provided for @computePoints.
  ///
  /// In en, this message translates to:
  /// **'Compute stroke points'**
  String get computePoints;

  /// No description provided for @pointCount.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to} points'**
  String pointCount(Object from, Object to);

  /// No description provided for @computedPoints.
  ///
  /// In en, this message translates to:
  /// **'{style}: {from} → {to} points'**
  String computedPoints(Object from, Object style, Object to);

  /// No description provided for @rdpFilter.
  ///
  /// In en, this message translates to:
  /// **'RDP point filter'**
  String get rdpFilter;

  /// No description provided for @rdpResult.
  ///
  /// In en, this message translates to:
  /// **'RDP filter: {from} → {to} points'**
  String rdpResult(Object from, Object to);

  /// No description provided for @touchHelperQuery.
  ///
  /// In en, this message translates to:
  /// **'Query / configure TouchHelper'**
  String get touchHelperQuery;

  /// No description provided for @penState.
  ///
  /// In en, this message translates to:
  /// **'Created: {created}, input: {input}, render: {render}; side-button eraser on'**
  String penState(Object created, Object input, Object render);

  /// No description provided for @enableMultiRegion.
  ///
  /// In en, this message translates to:
  /// **'Enable multi-region writing'**
  String get enableMultiRegion;

  /// No description provided for @restoreFullRegion.
  ///
  /// In en, this message translates to:
  /// **'Restore full-surface writing'**
  String get restoreFullRegion;

  /// No description provided for @multiRegionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Left/right writing regions and center exclusion zone enabled'**
  String get multiRegionEnabled;

  /// No description provided for @fullRegionRestored.
  ///
  /// In en, this message translates to:
  /// **'Full-surface writing restored'**
  String get fullRegionRestored;

  /// No description provided for @switchFingerState.
  ///
  /// In en, this message translates to:
  /// **'Switch finger-writing state'**
  String get switchFingerState;

  /// No description provided for @fingerState.
  ///
  /// In en, this message translates to:
  /// **'Finger writing: {state}'**
  String fingerState(Object state);

  /// No description provided for @clearScreen.
  ///
  /// In en, this message translates to:
  /// **'Clear screen'**
  String get clearScreen;

  /// No description provided for @screenCleared.
  ///
  /// In en, this message translates to:
  /// **'Screen cleared; strokes and statistics reset'**
  String get screenCleared;

  /// No description provided for @switchPenPipeline.
  ///
  /// In en, this message translates to:
  /// **'Switch stroke pipeline'**
  String get switchPenPipeline;

  /// No description provided for @manualPipelineHint.
  ///
  /// In en, this message translates to:
  /// **'Manual pipeline: the Onyx SDK app renderer takes over touch and native code draws strokes'**
  String get manualPipelineHint;

  /// No description provided for @touchHelperPipelineHint.
  ///
  /// In en, this message translates to:
  /// **'Switched back to TouchHelper raw rendering'**
  String get touchHelperPipelineHint;

  /// No description provided for @switchInput.
  ///
  /// In en, this message translates to:
  /// **'Switch writing input'**
  String get switchInput;

  /// No description provided for @openPenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open writing settings'**
  String get openPenSettings;

  /// No description provided for @closePenSettings.
  ///
  /// In en, this message translates to:
  /// **'Close writing settings'**
  String get closePenSettings;

  /// No description provided for @penPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Low-latency writing (stylus active {count} times)'**
  String penPageTitle(Object count);

  /// No description provided for @penInputSuffix.
  ///
  /// In en, this message translates to:
  /// **' · input {enabled}'**
  String penInputSuffix(Object enabled);

  /// No description provided for @tooltipSwitchPipeline.
  ///
  /// In en, this message translates to:
  /// **'Switch back to TouchHelper / to manual stroke pipeline'**
  String get tooltipSwitchPipeline;

  /// No description provided for @tooltipBackToTouchHelper.
  ///
  /// In en, this message translates to:
  /// **'Switch back to TouchHelper'**
  String get tooltipBackToTouchHelper;

  /// No description provided for @tooltipSwitchToManual.
  ///
  /// In en, this message translates to:
  /// **'Switch to manual stroke pipeline'**
  String get tooltipSwitchToManual;

  /// No description provided for @tooltipComputePoints.
  ///
  /// In en, this message translates to:
  /// **'Compute points of the latest stroke'**
  String get tooltipComputePoints;

  /// No description provided for @tooltipRegion.
  ///
  /// In en, this message translates to:
  /// **'Restore full-surface / enable multi-region writing'**
  String get tooltipRegion;

  /// No description provided for @tooltipTouchHelper.
  ///
  /// In en, this message translates to:
  /// **'Query / configure TouchHelper'**
  String get tooltipTouchHelper;

  /// No description provided for @tooltipFinger.
  ///
  /// In en, this message translates to:
  /// **'Switch finger-writing state'**
  String get tooltipFinger;

  /// No description provided for @tooltipForceRefresh.
  ///
  /// In en, this message translates to:
  /// **'Force a full refresh (diagnostic)'**
  String get tooltipForceRefresh;

  /// No description provided for @tooltipPenSettings.
  ///
  /// In en, this message translates to:
  /// **'Writing settings'**
  String get tooltipPenSettings;

  /// No description provided for @fullScreenRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Full refresh done'**
  String get fullScreenRefreshed;

  /// No description provided for @fullScreenRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Full refresh failed: {error}'**
  String fullScreenRefreshFailed(Object error);

  /// No description provided for @manualPipelineBody.
  ///
  /// In en, this message translates to:
  /// **'Manual pipeline: Onyx SDK app renderer; write with a stylus or injected touch trajectories'**
  String get manualPipelineBody;

  /// No description provided for @penWritingHint.
  ///
  /// In en, this message translates to:
  /// **'Write with a stylus in this area (strokes drawn by the native SDK)'**
  String get penWritingHint;

  /// No description provided for @switchPenStyle.
  ///
  /// In en, this message translates to:
  /// **'Switch pen style'**
  String get switchPenStyle;

  /// No description provided for @penStyle.
  ///
  /// In en, this message translates to:
  /// **'Pen style'**
  String get penStyle;

  /// No description provided for @setPenWidth.
  ///
  /// In en, this message translates to:
  /// **'Set pen width'**
  String get setPenWidth;

  /// No description provided for @toolbar.
  ///
  /// In en, this message translates to:
  /// **'Toolbar'**
  String get toolbar;

  /// No description provided for @lastStrokePoints.
  ///
  /// In en, this message translates to:
  /// **' · last stroke {count} points'**
  String lastStrokePoints(Object count);

  /// No description provided for @eraserSuffix.
  ///
  /// In en, this message translates to:
  /// **' (eraser)'**
  String get eraserSuffix;

  /// No description provided for @writingPoints.
  ///
  /// In en, this message translates to:
  /// **' · writing {count} points'**
  String writingPoints(Object count);

  /// No description provided for @strokePointStats.
  ///
  /// In en, this message translates to:
  /// **'{strokes} strokes / {points} points'**
  String strokePointStats(Object points, Object strokes);

  /// No description provided for @penWidth.
  ///
  /// In en, this message translates to:
  /// **'Pen width'**
  String get penWidth;

  /// No description provided for @pauseWriting.
  ///
  /// In en, this message translates to:
  /// **'Pause writing'**
  String get pauseWriting;

  /// No description provided for @resumeWriting.
  ///
  /// In en, this message translates to:
  /// **'Resume writing'**
  String get resumeWriting;

  /// No description provided for @penSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing settings'**
  String get penSettingsTitle;

  /// No description provided for @penSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Writing on e-ink only supports black; the options below affect latency, false touches and refresh strategy.'**
  String get penSettingsHint;

  /// No description provided for @fingerTouchProtection.
  ///
  /// In en, this message translates to:
  /// **'False-touch protection'**
  String get fingerTouchProtection;

  /// No description provided for @fingerTouchProtectionHint.
  ///
  /// In en, this message translates to:
  /// **'The SDK blocks finger writing instead of issuing a system-level touch exclusion region'**
  String get fingerTouchProtectionHint;

  /// No description provided for @setFingerTouchProtection.
  ///
  /// In en, this message translates to:
  /// **'Set false-touch protection'**
  String get setFingerTouchProtection;

  /// No description provided for @autoPause.
  ///
  /// In en, this message translates to:
  /// **'Auto-pause on system UI'**
  String get autoPause;

  /// No description provided for @autoPauseHint.
  ///
  /// In en, this message translates to:
  /// **'Pause writing when the notification or status bar appears, resume when it closes'**
  String get autoPauseHint;

  /// No description provided for @setAutoPause.
  ///
  /// In en, this message translates to:
  /// **'Set auto-pause'**
  String get setAutoPause;

  /// No description provided for @systemRender.
  ///
  /// In en, this message translates to:
  /// **'System direct rendering'**
  String get systemRender;

  /// No description provided for @systemRenderHint.
  ///
  /// In en, this message translates to:
  /// **'On: lowest latency via device-level drawing; off: strokes drawn by this example'**
  String get systemRenderHint;

  /// No description provided for @setSystemRender.
  ///
  /// In en, this message translates to:
  /// **'Set direct rendering'**
  String get setSystemRender;

  /// No description provided for @fingerWriting.
  ///
  /// In en, this message translates to:
  /// **'Finger writing'**
  String get fingerWriting;

  /// No description provided for @fingerWritingHint.
  ///
  /// In en, this message translates to:
  /// **'Allow fingers as an input device'**
  String get fingerWritingHint;

  /// No description provided for @setFingerWriting.
  ///
  /// In en, this message translates to:
  /// **'Set finger writing'**
  String get setFingerWriting;

  /// No description provided for @moveEraser.
  ///
  /// In en, this message translates to:
  /// **'Moving eraser'**
  String get moveEraser;

  /// No description provided for @moveEraserHint.
  ///
  /// In en, this message translates to:
  /// **'Hardware eraser erases the offscreen bitmap along its movement'**
  String get moveEraserHint;

  /// No description provided for @setMoveEraser.
  ///
  /// In en, this message translates to:
  /// **'Set moving eraser'**
  String get setMoveEraser;

  /// No description provided for @regionMode.
  ///
  /// In en, this message translates to:
  /// **'Writing region mode'**
  String get regionMode;

  /// No description provided for @setRegionMode.
  ///
  /// In en, this message translates to:
  /// **'Set writing region mode'**
  String get setRegionMode;

  /// No description provided for @penUpRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pen-up partial refresh'**
  String get penUpRefresh;

  /// No description provided for @penUpRefreshHint.
  ///
  /// In en, this message translates to:
  /// **'Partially refresh the stroke area after pen-up'**
  String get penUpRefreshHint;

  /// No description provided for @setPenUpRefresh.
  ///
  /// In en, this message translates to:
  /// **'Set pen-up partial refresh'**
  String get setPenUpRefresh;

  /// No description provided for @refreshInterval.
  ///
  /// In en, this message translates to:
  /// **'Refresh interval'**
  String get refreshInterval;

  /// No description provided for @setRefreshInterval.
  ///
  /// In en, this message translates to:
  /// **'Set pen-up refresh interval'**
  String get setRefreshInterval;

  /// No description provided for @milliseconds.
  ///
  /// In en, this message translates to:
  /// **'{value} ms'**
  String milliseconds(Object value);

  /// No description provided for @maxPressure.
  ///
  /// In en, this message translates to:
  /// **'Maximum touch pressure: {pressure}'**
  String maxPressure(Object pressure);

  /// No description provided for @receivedErasePoints.
  ///
  /// In en, this message translates to:
  /// **'Received {count} erase points'**
  String receivedErasePoints(Object count);

  /// No description provided for @receivedStrokePoints.
  ///
  /// In en, this message translates to:
  /// **'Received {count} stroke points'**
  String receivedStrokePoints(Object count);

  /// No description provided for @webExitRequested.
  ///
  /// In en, this message translates to:
  /// **'Web page requested to exit writing mode'**
  String get webExitRequested;

  /// No description provided for @noBackPage.
  ///
  /// In en, this message translates to:
  /// **'No page to go back to'**
  String get noBackPage;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @load.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get load;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @webContrast.
  ///
  /// In en, this message translates to:
  /// **'E-ink contrast optimization'**
  String get webContrast;

  /// No description provided for @webContrastHint.
  ///
  /// In en, this message translates to:
  /// **'EpdController.setWebViewContrastOptimize (disabled automatically while writing)'**
  String get webContrastHint;

  /// No description provided for @webPenWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing on web pages'**
  String get webPenWriting;

  /// No description provided for @webStrokeStats.
  ///
  /// In en, this message translates to:
  /// **'TouchHelper.create(WebView), {count} stroke segments'**
  String webStrokeStats(Object count);

  /// No description provided for @webEraserStats.
  ///
  /// In en, this message translates to:
  /// **' ({count} eraser segments)'**
  String webEraserStats(Object count);

  /// No description provided for @powerTitle.
  ///
  /// In en, this message translates to:
  /// **'Power & screen saver'**
  String get powerTitle;

  /// No description provided for @wakeLockHint.
  ///
  /// In en, this message translates to:
  /// **'Prevent the device from going idle during long tasks'**
  String get wakeLockHint;

  /// No description provided for @holdWakeLock.
  ///
  /// In en, this message translates to:
  /// **'Hold WakeLock'**
  String get holdWakeLock;

  /// No description provided for @releaseImmediately.
  ///
  /// In en, this message translates to:
  /// **'Release immediately when turned off'**
  String get releaseImmediately;

  /// No description provided for @wakeLockTimed.
  ///
  /// In en, this message translates to:
  /// **'Hold for {seconds} seconds'**
  String wakeLockTimed(Object seconds);

  /// No description provided for @wakeLockHeld.
  ///
  /// In en, this message translates to:
  /// **'Held for {seconds} seconds'**
  String wakeLockHeld(Object seconds);

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @forceRelease.
  ///
  /// In en, this message translates to:
  /// **'Force release'**
  String get forceRelease;

  /// No description provided for @dreamService.
  ///
  /// In en, this message translates to:
  /// **'BOOX screen saver service'**
  String get dreamService;

  /// No description provided for @dreamServiceHint.
  ///
  /// In en, this message translates to:
  /// **'OnyxDreamService is registered with the plugin'**
  String get dreamServiceHint;

  /// No description provided for @dreamInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open Settings → Screen saver / Daydream and select this app to enable it.\n\nService features:\n• Non-interactive, full screen, periodically refreshes text at random positions\n• Holds WakeLock via WakeLockHolder while refreshing\n• Wakes the device with AlarmManager\n• Delays entry into Doze to reduce power use\n\nTo remove the service, delete this from the host Manifest:\n<service tools:node=\"remove\" android:name=\"...\" />'**
  String get dreamInstructions;

  /// No description provided for @readAdvancedFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read advanced state: {error}'**
  String readAdvancedFailed(Object error);

  /// No description provided for @advancedTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced SDK'**
  String get advancedTitle;

  /// No description provided for @readingAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Reading advanced SDK state…'**
  String get readingAdvanced;

  /// No description provided for @hardwareSection.
  ///
  /// In en, this message translates to:
  /// **'Hardware & active stylus'**
  String get hardwareSection;

  /// No description provided for @hardwareHint.
  ///
  /// In en, this message translates to:
  /// **'Read-only state from BaseDevice'**
  String get hardwareHint;

  /// No description provided for @wifiBluetooth.
  ///
  /// In en, this message translates to:
  /// **'WiFi / Bluetooth'**
  String get wifiBluetooth;

  /// No description provided for @stylusSupport.
  ///
  /// In en, this message translates to:
  /// **'Active stylus support'**
  String get stylusSupport;

  /// No description provided for @stylusBattery.
  ///
  /// In en, this message translates to:
  /// **'Stylus battery'**
  String get stylusBattery;

  /// No description provided for @stylusHaptic.
  ///
  /// In en, this message translates to:
  /// **'Stylus haptics'**
  String get stylusHaptic;

  /// No description provided for @wirelessCharging.
  ///
  /// In en, this message translates to:
  /// **'Wireless charging'**
  String get wirelessCharging;

  /// No description provided for @powerSave.
  ///
  /// In en, this message translates to:
  /// **'Power saving'**
  String get powerSave;

  /// No description provided for @tfUsbStorage.
  ///
  /// In en, this message translates to:
  /// **'TF / USB storage'**
  String get tfUsbStorage;

  /// No description provided for @ipAddress.
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get ipAddress;

  /// No description provided for @shutdownTimeout.
  ///
  /// In en, this message translates to:
  /// **'Shutdown / standby timeout'**
  String get shutdownTimeout;

  /// No description provided for @networkSection.
  ///
  /// In en, this message translates to:
  /// **'Network status'**
  String get networkSection;

  /// No description provided for @networkHint.
  ///
  /// In en, this message translates to:
  /// **'SSID may require Android location permission'**
  String get networkHint;

  /// No description provided for @networkConnected.
  ///
  /// In en, this message translates to:
  /// **'Network connected'**
  String get networkConnected;

  /// No description provided for @wifiConnected.
  ///
  /// In en, this message translates to:
  /// **'WiFi connected'**
  String get wifiConnected;

  /// No description provided for @signalRate.
  ///
  /// In en, this message translates to:
  /// **'Signal / rate'**
  String get signalRate;

  /// No description provided for @enableWifi.
  ///
  /// In en, this message translates to:
  /// **'Enable WiFi'**
  String get enableWifi;

  /// No description provided for @wifiEnabledRequest.
  ///
  /// In en, this message translates to:
  /// **'Enable requested'**
  String get wifiEnabledRequest;

  /// No description provided for @disableWifi.
  ///
  /// In en, this message translates to:
  /// **'Disable WiFi'**
  String get disableWifi;

  /// No description provided for @wifiDisabledRequest.
  ///
  /// In en, this message translates to:
  /// **'Disable requested'**
  String get wifiDisabledRequest;

  /// No description provided for @frontLightAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Front-light high-level info'**
  String get frontLightAdvanced;

  /// No description provided for @frontLightAdvancedHint.
  ///
  /// In en, this message translates to:
  /// **'Ranges, natural light and warm/cold light from FrontLightController'**
  String get frontLightAdvancedHint;

  /// No description provided for @brightnessRange.
  ///
  /// In en, this message translates to:
  /// **'Brightness range / current'**
  String get brightnessRange;

  /// No description provided for @levelRange.
  ///
  /// In en, this message translates to:
  /// **'Level range'**
  String get levelRange;

  /// No description provided for @warmCold.
  ///
  /// In en, this message translates to:
  /// **'Warm / cold light'**
  String get warmCold;

  /// No description provided for @warmColdConfig.
  ///
  /// In en, this message translates to:
  /// **'Warm / cold config values'**
  String get warmColdConfig;

  /// No description provided for @naturalLightPlus.
  ///
  /// In en, this message translates to:
  /// **'Natural light +1'**
  String get naturalLightPlus;

  /// No description provided for @naturalLightMinus.
  ///
  /// In en, this message translates to:
  /// **'Natural light -1'**
  String get naturalLightMinus;

  /// No description provided for @increased.
  ///
  /// In en, this message translates to:
  /// **'Increased'**
  String get increased;

  /// No description provided for @decreased.
  ///
  /// In en, this message translates to:
  /// **'Decreased'**
  String get decreased;

  /// No description provided for @deviceRejected.
  ///
  /// In en, this message translates to:
  /// **'Device did not accept'**
  String get deviceRejected;

  /// No description provided for @epdAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced EPD refresh'**
  String get epdAdvanced;

  /// No description provided for @systemAppMode.
  ///
  /// In en, this message translates to:
  /// **'System/app refresh modes: {modes}'**
  String systemAppMode(Object modes);

  /// No description provided for @fastScheme.
  ///
  /// In en, this message translates to:
  /// **'Fast scheme'**
  String get fastScheme;

  /// No description provided for @applied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get applied;

  /// No description provided for @gcRefresh.
  ///
  /// In en, this message translates to:
  /// **'GC interval refresh'**
  String get gcRefresh;

  /// No description provided for @refreshed.
  ///
  /// In en, this message translates to:
  /// **'Refreshed'**
  String get refreshed;

  /// No description provided for @regalGcRefresh.
  ///
  /// In en, this message translates to:
  /// **'Regal GC refresh'**
  String get regalGcRefresh;

  /// No description provided for @resetEpd.
  ///
  /// In en, this message translates to:
  /// **'Reset EPD'**
  String get resetEpd;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetDone;

  /// No description provided for @closePenStyle.
  ///
  /// In en, this message translates to:
  /// **'Close pen style'**
  String get closePenStyle;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @resetUpdateList.
  ///
  /// In en, this message translates to:
  /// **'Reset update list'**
  String get resetUpdateList;

  /// No description provided for @resetListDone.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetListDone;

  /// No description provided for @systemCapabilities.
  ///
  /// In en, this message translates to:
  /// **'System capabilities'**
  String get systemCapabilities;

  /// No description provided for @systemInversion.
  ///
  /// In en, this message translates to:
  /// **'Global inversion'**
  String get systemInversion;

  /// No description provided for @systemInversionHint.
  ///
  /// In en, this message translates to:
  /// **'SystemInversionState; some firmware may ignore it'**
  String get systemInversionHint;

  /// No description provided for @checkFirmware.
  ///
  /// In en, this message translates to:
  /// **'Check firmware online'**
  String get checkFirmware;

  /// No description provided for @firmwareUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available: {version}'**
  String firmwareUpdateAvailable(Object version);

  /// No description provided for @noUpdate.
  ///
  /// In en, this message translates to:
  /// **'No update: {version}'**
  String noUpdate(Object version);

  /// No description provided for @wifiLowPowerTimeout.
  ///
  /// In en, this message translates to:
  /// **'WiFi low-power timeout'**
  String get wifiLowPowerTimeout;

  /// No description provided for @screenSaverConfig.
  ///
  /// In en, this message translates to:
  /// **'Screen saver configuration'**
  String get screenSaverConfig;

  /// No description provided for @screenSaverConfigHint.
  ///
  /// In en, this message translates to:
  /// **'Current configuration from ScreenSaverManager'**
  String get screenSaverConfigHint;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @dirFormat.
  ///
  /// In en, this message translates to:
  /// **'Directory / format'**
  String get dirFormat;

  /// No description provided for @startIndex.
  ///
  /// In en, this message translates to:
  /// **'Start index'**
  String get startIndex;

  /// No description provided for @rotationAngle.
  ///
  /// In en, this message translates to:
  /// **'Rotation angle'**
  String get rotationAngle;

  /// No description provided for @grayscale.
  ///
  /// In en, this message translates to:
  /// **'Grayscale conversion'**
  String get grayscale;

  /// No description provided for @resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolution;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
