# onyx_device_plugin

<div align="center">
  <a href="https://github.com/runoob-coder/onyx_device_flutter_plugin" target="_blank" rel="noopener">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/runoob-coder/onyx_device_flutter_plugin/main/BOOX-dark.webp">
      <img src="https://raw.githubusercontent.com/runoob-coder/onyx_device_flutter_plugin/main/BOOX.webp" width="200" style="width: 200px;" alt="onyx_device_flutter_plugin">
    </picture>
  </a>
</div>

文石（BOOX / Onyx）Android 墨水屏设备的 Flutter 插件，基于官方 Onyx SDK 封装了屏幕刷新、前光、系统集成、字典与阅读、EAC、电源管理、低延迟手写和墨水屏 WebView。

**仅支持 Android，`minSdk 26`。** 多数能力依赖文石设备与对应固件，未支持的调用会返回结构化 `PlatformException`，不会崩溃。

[![Pub Version](https://img.shields.io/pub/v/onyx_device_plugin.svg)][pub]
[![API Reference](https://img.shields.io/badge/API-Reference-0175C2.svg)][api]
[![CI](https://img.shields.io/github/actions/workflow/status/runoob-coder/onyx_device_flutter_plugin/ci.yml?branch=main&label=CI)][ci]
[![GitHub stars](https://img.shields.io/github/stars/runoob-coder/onyx_device_flutter_plugin.svg?style=social)][repo]
[![Ask DeepWiki](https://deepwiki.com/badge.svg)][deepwiki]

Language: [English](README.md) | 简体中文

## 🚀 接入

通过 pub.dev 安装：

```yaml
dependencies:
  onyx_device_plugin: ^0.1.0
```

### ⚙️ Android 配置

1. 在 `android/settings.gradle.kts`（`dependencyResolutionManagement.repositories`）或 `android/build.gradle.kts`（`allprojects.repositories`）加入文石仓库：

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

2. 覆盖应用标签。SDK AAR 同样声明了 `android:label`，不覆盖会导致清单合并失败：

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <application android:label="your_app_name" tools:replace="android:label" />
</manifest>
```

插件已声明 `INTERNET`、`WRITE_SETTINGS`、`KILL_BACKGROUND_PROCESSES`、面向 `com.onyx` 组件的 `<queries>`、NeoReader 用的 `FileProvider` 以及 `OnyxDreamService`。修改合并规则时请保留 `<queries>`，否则 Android 11+ 的包可见性过滤会让系统组件跳转失败。

3. 原生库去重。库模块的 packaging 规则**不会**传递给宿主应用：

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

4. `minSdk = 26`（Pen SDK 要求）。

### 📦 依赖的 SDK

| 构件 | 版本 |
| --- | --- |
| `com.onyx.android.sdk:onyxsdk-device` | 1.3.7 |
| `com.onyx.android.sdk:onyxsdk-pen` | 1.5.9 |
| `org.lsposed.hiddenapibypass:hiddenapibypass` | 4.3 |

`onyxsdk-pen:1.5.9` 只内置 `arm64-v8a` native 库，32 位设备与 x86 模拟器无法使用低延迟手写。Pen SDK 的 R8 keep 规则已随 `android/consumer-rules.pro` 提供。

## 📖 使用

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

| 入口 | 能力 |
| --- | --- |
| `plugin.device` | 能力探测、机型/存储/固件信息、设备状态、系统属性；硬件/主动笔状态、网络与 WiFi、SDK 目录、系统配置、在线固件检查 |
| `plugin.epd` | 局刷 / Regal / 全刷、刷新预设与模式、对比度、抖动、亮度与饱和度、EPD 状态与特性开关；系统/应用刷新档位、GC 变体、CTP 禁用区、手写区域与画笔样式 |
| `plugin.frontLight` | 单前光 / 冷暖 / CTM 通道与档位、通道开关、系统亮度面板、`WRITE_SETTINGS` 引导；`FrontLightController` 自然光/冷暖光高层 API |
| `plugin.system` | 全屏、系统设置与主界面模块、旋转、状态栏、音量面板、系统广播、全局反色 |
| `plugin.dictionary`<br>`plugin.screenResource`<br>`plugin.reader` | 字典查询、屏保/关机图/壁纸、NeoReader 打开书籍 / 进度 / 重启 |
| `plugin.eac` | EAC 状态查询与开关 |
| `plugin.power` | WakeLock 获取 / 释放 / 查询、屏保服务 |
| `OnyxPenView` + `OnyxPenController` | TouchHelper SurfaceView：8 种笔型、整段笔迹回调、橡皮、手动/托管笔迹管线、点列滤波、多区域书写、坐标映射 |
| `OnyxWebView` + `OnyxWebViewController` | 墨水屏对比度优化、网页导航、网页书写 |

## ✍️ 手写与 WebView

两者均为 PlatformView，控制器通过 `onViewCreated` 获取。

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

`example/lib/pages/` 演示主要控制器命令与回调；新增的「SDK 高级能力」页（`advanced_page.dart`）展示硬件/网络/前光高层 API、EPD 高级刷新、屏保配置与在线固件检查。完整命令清单由 `example/integration_test/` 覆盖。

## ⚠️ 注意事项

- `OnyxPenView` 已处理原生抬笔局刷回调，抬笔局刷默认关闭；手指书写需同时调用 `setFingerTouchEnabled(true)` 与 `setFingerTouchState(OnyxPenFingerState.drawing)`。
- 笔迹一律由 Android 原生视图 + Onyx SDK 渲染，不使用 Flutter 自绘：`OnyxPenView` 用 `initExpensiveAndroidView` 强制 Hybrid Composition，SurfaceView 设为 `setZOrderOnTop(true)`（Virtual Display / media overlay 下原生 Surface 不会显示）；工具栏放在 `Scaffold.bottomNavigationBar`，避免被原生 Surface 覆盖。
- `setManualTouchCapture(true)` 把 `TouchHelper` 切到 `FEATURE_APP_TOUCH_RENDER`：默认渲染器只读内核 Wacom 数字化仪，App 渲染器从宿主 View 的 `onTouch` 取点，由 `EpdController` 按 8 种 `OnyxPenStyle` 原生绘制，并通过 `RawInputCallback` 上报完整笔迹。`feedManualPoints()` 仍提供公开的 SDK 点列 API。
- 部分 EPD / 系统接口需要已附加 Activity；亮度、饱和度的取值范围由固件决定。
- `OnyxDreamService` 随插件清单注册，不需要时可用 `tools:node="remove"` 移除。
- 文石仓库使用 HTTP，生产环境建议锁定版本并使用受控镜像。

## 🔗 相关仓库

- [onyx-intl/OnyxAndroidDemo][onyx-demo]：Onyx-Intl 官方 Android SDK 示例。

## 💛 支持

如果 `onyx_device_plugin` 帮到了你，点个星只要几秒，也能让更多 Flutter 开发者发现它。

- ⭐ [在 GitHub 上点星][repo]

## [☕️ 请我喝奶茶](https://www.noob-coder.com/buy-me-a-coffee)

| 赞赏码 WeChat | 支付宝 Alipay |
| :---: | :---: |
| <img src="https://github.com/runoob-coder/runoob-coder/raw/main/public/appreciate.avif" width="200" style="width: 200px;" alt="赞赏码 WeChat" /> | <img src="https://github.com/runoob-coder/runoob-coder/raw/main/public/alipay.avif" width="200" style="width: 200px;" alt="支付宝 Alipay" /> |

[repo]: https://github.com/runoob-coder/onyx_device_flutter_plugin
[pub]: https://pub.dev/packages/onyx_device_plugin
[api]: https://pub-web.flutter-io.cn/documentation/onyx_device_plugin/latest/
[ci]: https://github.com/runoob-coder/onyx_device_flutter_plugin/actions/workflows/ci.yml
[deepwiki]: https://deepwiki.com/runoob-coder/onyx_device_flutter_plugin
[onyx-demo]: https://github.com/onyx-intl/OnyxAndroidDemo
