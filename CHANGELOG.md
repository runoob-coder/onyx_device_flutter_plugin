## 0.1.0

- 🧩 Typed APIs for device info/capabilities, EPD refresh, front light, system integration, dictionary/reader, EAC and power.
- ✍️ `OnyxPenView` / `OnyxWebView` PlatformViews with native Onyx SDK handwriting, stroke batches, eraser and in-page writing.
- 🖊️ Manual touch capture and managed drawing: `feedManualPoints()`, `setManualTouchCapture()`, `EpdPenManager`, point filtering, multi-region writing and coordinate mapping.
- 🔧 Onyx SDK `onyxsdk-device:1.3.7`, `onyxsdk-pen:1.5.9`, `hiddenapibypass:4.3`; Android `minSdk 26`, arm64 for pen input.
- 🛡️ Capability probing, structured errors and component checks before launching system screens.
- ✅ Dart contract tests, widget tests, Kotlin unit tests and on-device integration tests.
