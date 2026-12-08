# onyx_device_plugin

<div align="center">
  <a href="https://github.com/runoob-coder/onyx_device_flutter_plugin" target="_blank" rel="noopener">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/runoob-coder/onyx_device_flutter_plugin/main/BOOX-dark.webp">
      <img src="https://raw.githubusercontent.com/runoob-coder/onyx_device_flutter_plugin/main/BOOX.webp" width="200" style="width: 200px;" alt="onyx_device_flutter_plugin">
    </picture>
  </a>
</div>

Flutter plugin for BOOX (Onyx) Android e-ink devices. It wraps the official Onyx SDK behind small, typed Dart APIs for EPD refresh, front light, system integration, reader/dictionary, EAC, power management, low-latency handwriting and an e-ink WebView.

**Android only, `minSdk 26`.** Most features require BOOX hardware and matching firmware; unsupported calls return a structured `PlatformException` instead of crashing.

[![Pub Version](https://img.shields.io/pub/v/onyx_device_plugin.svg)][pub]
[![API Reference](https://img.shields.io/badge/API-Reference-0175C2.svg)][api]
[![CI](https://img.shields.io/github/actions/workflow/status/runoob-coder/onyx_device_flutter_plugin/ci.yml?branch=main&label=CI)][ci]
[![GitHub stars](https://img.shields.io/github/stars/runoob-coder/onyx_device_flutter_plugin.svg?style=social)][repo]
[![Ask DeepWiki](https://deepwiki.com/badge.svg)][deepwiki]

Language: English | [简体中文](https://github.com/runoob-coder/onyx_device_flutter_plugin/blob/main/README_CN.md)

## 🚀 Install

Install from pub.dev:

```yaml
dependencies:
  onyx_device_plugin: ^0.1.0
```

### ⚙️ Android setup

1. Add the BOOX Maven repositories to `android/settings.gradle.kts` (`dependencyResolutionManagement.repositories`) or `android/build.gradle.kts` (`allprojects.repositories`):

```kotlin
maven {
    url = uri("http://repo.boox.com/repository/proxy-public/")
    isAllowInsecureProtocol = true
}
maven {
    url = uri("http://repo.boox.com/repository/maven-public/")
    isAllowInsecureProtocol = true
}
```

2. Override the app label — the SDK AARs also declare `android:label`, so manifest merging fails without it:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <application android:label="your_app_name" tools:replace="android:label" />
</manifest>
```

The plugin already declares `INTERNET`, `WRITE_SETTINGS`, `KILL_BACKGROUND_PROCESSES`, `<queries>` for `com.onyx` components, a `FileProvider` for NeoReader, and the `OnyxDreamService`. Keep `<queries>` when changing merge rules, otherwise Android 11+ package visibility filtering breaks system launches.

3. De-duplicate native libraries — packaging rules from a library module are **not** inherited by the host app:

```kotlin
android {
    packaging {
        jniLibs {
            pickFirsts += "lib/*/libc++_shared.so"
            excludes += "lib/*/libc++.so"
        }
    }
}
```

4. Set `minSdk = 26` (required by the pen SDK).

### 📦 Bundled SDK

| Artifact | Version |
| --- | --- |
| `com.onyx.android.sdk:onyxsdk-device` | 1.3.7 |
| `com.onyx.android.sdk:onyxsdk-pen` | 1.5.9 |
| `org.lsposed.hiddenapibypass:hiddenapibypass` | 4.3 |

`onyxsdk-pen:1.5.9` ships only an `arm64-v8a` native library, so low-latency handwriting is unavailable on 32-bit devices and x86 emulators. R8 keep rules for the pen SDK are bundled in `android/consumer-rules.pro`.

## 📖 Usage

```dart
import 'package:onyx_device_plugin/onyx_device_plugin.dart';

final plugin = const OnyxDevicePlugin();

// Gate optional features with capabilities.isOnyxDevice, supportsPen, ...
final capabilities = await plugin.device.getCapabilities();

await plugin.epd.setRefreshMode(OnyxRefreshMode.regal);
await plugin.epd.partialRefresh(regal: true);

final light = await plugin.frontLight.getState();
for (final channel in light.channels) {
  await plugin.frontLight.setValue(channel.channel, channel.value);
}

await plugin.dictionary.query('hello');
if (capabilities.isSystemLauncherInstalled) {
  await plugin.system.openModule(OnyxSystemModule.applicationManagement);
}
await plugin.power.acquireWakeLock('sync', durationMs: 5000);
```

## 📚 API

| Entry | Scope |
| --- | --- |
| `plugin.device` | Capability probe, device/storage/firmware info, device status, system properties; hardware/active-pen status, network & WiFi, SDK paths, system config, online firmware check |
| `plugin.epd` | Partial / Regal / full refresh, presets, update modes, contrast, dither, brightness & saturation, EPD status and feature toggles; system/app refresh options, GC variants, CTP disable regions, handwriting regions, painter style |
| `plugin.frontLight` | FL / warm+cold / CTM channels, values, channel power, system brightness panel, `WRITE_SETTINGS` guidance; high-level `FrontLightController` brightness and warm/cold APIs |
| `plugin.system` | Fullscreen, settings and launcher modules, rotation, status bar, volume panel, system broadcasts, global inversion |
| `plugin.dictionary`<br>`plugin.screenResource`<br>`plugin.reader` | Dictionary lookup, screensaver/shutdown/wallpaper images, NeoReader open / progress / restart |
| `plugin.eac` | EAC status and toggles |
| `plugin.power` | WakeLock acquire / release / query, dream (screensaver) service |
| `OnyxPenView` + `OnyxPenController` | TouchHelper SurfaceView: 8 pen styles, stroke batches, eraser, manual/managed stroke pipelines, point filtering, multi-region writing, coordinate mapping |
| `OnyxWebView` + `OnyxWebViewController` | EPD contrast optimization, navigation, in-page handwriting |

## ✍️ Pen & WebView

Both are PlatformViews; controllers arrive through `onViewCreated`.

```dart
late OnyxPenController pen;

OnyxPenView(
  initialStyle: OnyxPenStyle.fountain,
  regionMode: OnyxPenRegionMode.single,
  disableFingerTouchWhileWriting: false, // off by default (system-level CTP)
  autoPauseEnabled: true,                // on by default
  onViewCreated: (controller) => pen = controller,
  onStroke: (stroke) { /* full stroke on pen up */ },
  onPenActive: (point) { /* pen enters sensing range */ },
);

OnyxWebView(
  initialUrl: 'https://example.com',
  contrastOptimize: true,
  onViewCreated: (controller) => controller.setPenEnabled(true),
);
```

`example/lib/pages/` shows the main controller commands and callbacks, including the new "Advanced SDK" page (`advanced_page.dart`) for hardware/network/high-level front light APIs, advanced EPD refresh, screensaver config and online firmware check; `example/integration_test/` covers the full command set.

## ⚠️ Notes

- `OnyxPenView` sets `setZOrderMediaOverlay(true)` and handles the native pen-up refresh callback; pen-up refresh is off by default. Finger drawing requires `setFingerTouchEnabled(true)` plus `setFingerTouchState(OnyxPenFingerState.drawing)`.
- Native rendering only, no Flutter custom painting: `OnyxPenView` uses `initExpensiveAndroidView` to force real Hybrid Composition and `setZOrderOnTop(true)` on the SurfaceView (Virtual Display / media overlay does not display the native surface); the toolbar lives in `Scaffold.bottomNavigationBar` so it is not covered.
- `setManualTouchCapture(true)` switches `TouchHelper` to `FEATURE_APP_TOUCH_RENDER`: the default renderer only reads the kernel Wacom digitizer, while the App renderer takes points from the host View's `onTouch` and lets `EpdController` draw all 8 `OnyxPenStyle` values natively, reporting complete strokes through `RawInputCallback`. `feedManualPoints()` remains available as a public SDK point API.
- Some EPD/system calls need an attached Activity; brightness and saturation ranges are firmware-defined.
- `OnyxDreamService` is registered by the plugin manifest; remove it with `tools:node="remove"` if unused.
- The BOOX repositories use plain HTTP — pin versions and use a controlled mirror in production.

## 🔗 Related repositories

- [onyx-intl/OnyxAndroidDemo][onyx-demo]: Official Onyx-Intl Android SDK demo.

## 💛 Support

If `onyx_device_plugin` helps you, a star takes only a second and helps other Flutter developers find it.

- ⭐ [Star on GitHub][repo]

## [☕️ Buy Me a Coffee](https://www.noob-coder.com/buy-me-a-coffee)

| Buy Me a Coffee | Donate with PayPal |
| :---: | :---: |
| <a href="https://ko-fi.com/noob_coder" target="_blank" rel="noopener"><img src="https://github.com/runoob-coder/runoob-coder/raw/main/public/kofi6.webp" width="200" style="width: 200px;" alt="Buy Me a Coffee at ko-fi.com" /></a> | <a href="https://paypal.me/runoobcoder" target="_blank" rel="noopener"><img src="https://github.com/runoob-coder/runoob-coder/raw/main/public/paypal-donate-button.avif" width="200" style="width: 200px;" alt="Donate with PayPal" /></a> |

[repo]: https://github.com/runoob-coder/onyx_device_flutter_plugin
[pub]: https://pub.dev/packages/onyx_device_plugin
[api]: https://pub.dev/documentation/onyx_device_plugin/latest/
[ci]: https://github.com/runoob-coder/onyx_device_flutter_plugin/actions/workflows/ci.yml
[deepwiki]: https://deepwiki.com/runoob-coder/onyx_device_flutter_plugin
[onyx-demo]: https://github.com/onyx-intl/OnyxAndroidDemo
