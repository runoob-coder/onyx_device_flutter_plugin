package com.noob_coder.onyx_device_plugin

import android.app.Activity
import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import android.graphics.Paint
import android.graphics.Rect
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import com.onyx.android.sdk.api.device.DeviceEnvironment
import com.onyx.android.sdk.api.device.EpdDeviceManager
import com.onyx.android.sdk.api.device.FrontLightController
import com.onyx.android.sdk.api.device.GlobalContrastController
import com.onyx.android.sdk.api.device.OTAManager
import com.onyx.android.sdk.api.device.brightness.BaseBrightnessProvider
import com.onyx.android.sdk.api.device.brightness.BrightnessController
import com.onyx.android.sdk.api.device.eac.SimpleEACManage
import com.onyx.android.sdk.api.device.epd.EpdController
import com.onyx.android.sdk.api.device.epd.UpdateMode
import com.onyx.android.sdk.api.device.epd.UpdateOption
import com.onyx.android.sdk.api.device.screensaver.ScreenResourceManager
import com.onyx.android.sdk.api.device.screensaver.ScreenSaverConfig
import com.onyx.android.sdk.api.device.screensaver.ScreenSaverManager
import com.onyx.android.sdk.api.utils.NetworkUtil
import com.onyx.android.sdk.common.request.WakeLockHolder
import com.onyx.android.sdk.data.DictionaryQuery
import com.onyx.android.sdk.device.BaseDevice
import com.onyx.android.sdk.device.Device
import com.onyx.android.sdk.device.EnvironmentUtil
import com.onyx.android.sdk.firmware.request.FirmwareUpdateRequest
import com.onyx.android.sdk.global.inversion.SystemInversionState
import com.onyx.android.sdk.utils.BroadcastHelper
import com.onyx.android.sdk.utils.DeviceBroadcastHelper
import com.onyx.android.sdk.utils.DeviceUtils
import com.onyx.android.sdk.utils.DictionaryUtil
import com.onyx.android.sdk.utils.FileUtils
import com.onyx.android.sdk.utils.JSONUtils
import com.onyx.android.sdk.utils.RotationUtils
import com.onyx.android.sdk.utils.SystemPropertiesUtil
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import org.json.JSONObject

internal class OnyxApiHandler(
    private val context: Context,
    private val activityProvider: () -> Activity?,
    private val executor: ExecutorService,
) {
    // Lazy creation keeps pure JVM unit tests constructible without background callbacks.
    private val mainHandler: Handler by lazy { Handler(Looper.getMainLooper()) }

    // Acquire and release must use the same holder, or `isHeld()` never sees the lock.
    private val wakeLockHolder = WakeLockHolder()

    fun handle(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "device.getCapabilities" -> respond(result) { capabilities() }
            "device.getInfo" -> respond(result) { deviceInfo() }
            "device.getStorageInfo" -> respond(result) { storageInfo() }
            "device.getFirmwareInfo" -> background(result) {
                OTAManager.getCurrentFirmware(context)?.let(JSONUtils::toJson)
            }
            "device.getStatus" -> respond(result) { deviceStatus() }
            "device.getSystemProperty" -> respond(result) {
                DeviceUtils.getSystemProperty(requiredString(call, "key")).orEmpty()
            }
            "device.getHardwareStatus" -> respond(result) { hardwareStatus() }
            "device.getEnvironmentPaths" -> respond(result) { environmentPaths() }
            "device.getNetworkStatus" -> respond(result) { networkStatus() }
            "device.setWifiEnabled" -> respond(result) {
                NetworkUtil.enableWiFi(context, requiredBoolean(call, "enabled"))
                null
            }
            "device.toggleWifi" -> respond(result) {
                NetworkUtil.toggleWiFi(context)
                null
            }
            "device.setLowWorkTimeout" -> respond(result) {
                setLowWorkTimeout(call)
                null
            }
            "device.setStandbyByPowerButton" -> respond(result) {
                DeviceBroadcastHelper.enableStandbyByPressPowerButton(
                    context,
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            "device.getSystemConfig" -> respond(result) {
                val key = requiredString(call, "key")
                Device.currentDevice().readSystemConfig(context, key).orEmpty()
            }
            "device.setSystemConfig" -> respond(result) {
                val key = requiredString(call, "key")
                val value = call.argument<String>("value").orEmpty()
                Device.currentDevice().saveSystemConfig(context, key, value)
                null
            }
            "device.setPowerOffTimeout" -> respond(result) {
                val seconds = requiredInt(call, "seconds")
                Device.currentDevice().setPowerOffTimeout(seconds)
                null
            }
            "device.setStandbyTimeout" -> respond(result) {
                val seconds = requiredInt(call, "seconds")
                Device.currentDevice().setStandbyTimeout(seconds)
                null
            }
            "device.goToSleep" -> respond(result) {
                Device.currentDevice().gotoSleep(context)
                null
            }
            "device.checkFirmwareUpdate" -> background(result) { firmwareUpdateInfo() }
            "epd.getRefreshMode" -> respond(result) {
                Device.currentDevice().appScopeRefreshMode.name
            }
            "epd.setRefreshMode" -> respond(result) {
                Device.currentDevice().appScopeRefreshMode =
                    UpdateOption.valueOf(requiredString(call, "mode"))
                null
            }
            "epd.setGcInterval" -> respond(result) {
                EpdDeviceManager.setGcInterval(requiredInt(call, "interval"))
                null
            }
            "epd.partialRefresh" -> refreshView(result, call.argument<Boolean>("regal") == true)
            "epd.fullRefresh" -> respond(result) {
                EpdController.repaintEveryThing(UpdateMode.GC)
                null
            }
            "epd.setAnimationMode" -> respond(result) {
                if (requiredBoolean(call, "enabled")) {
                    EpdDeviceManager.enterAnimationUpdate(true)
                } else {
                    EpdDeviceManager.exitAnimationUpdate(true)
                }
                null
            }
            "epd.setAppUpdateMode" -> respond(result) {
                setAppUpdateMode(requiredString(call, "mode"))
                null
            }
            "epd.setTransientUpdate" -> respond(result) {
                if (requiredBoolean(call, "enabled")) {
                    EpdController.applyTransientUpdate(UpdateMode.ANIMATION_X)
                } else {
                    EpdController.clearTransientUpdate(true)
                }
                null
            }
            "epd.isHighContrastEnabled" -> respond(result) {
                GlobalContrastController.isHighContrastEnabled()
            }
            "epd.setHighContrastEnabled" -> {
                val activity = requireActivity()
                activity.window.decorView.post {
                    respond(result) {
                        GlobalContrastController.setHighContrastEnabled(
                            requiredBoolean(call, "enabled"),
                        )
                        null
                    }
                }
            }
            "epd.setDitherEnabled" -> respond(result) {
                EpdController.enableDither(requiredBoolean(call, "enabled"))
                null
            }
            "epd.setDisplayBrightness" -> respond(result) {
                EpdController.applyBrightness(requiredInt(call, "value"))
                null
            }
            "epd.setDisplaySaturation" -> respond(result) {
                EpdController.applySaturation(requiredInt(call, "value"))
                null
            }
            "epd.enableNightModeAndClear" -> respond(result) {
                EpdController.enableNightModeAndClear()
                null
            }
            "epd.setUpRegalPlus" -> respond(result) {
                val decorView = requireActivity().window.decorView
                decorView.post { EpdController.setUpRegalPlus(decorView) }
                null
            }
            "epd.getStatus" -> respond(result) { epdStatus() }
            "epd.setFeature" -> respond(result) {
                setEpdFeature(call)
                null
            }
            "epd.applyDisplayTuning" -> respond(result) {
                applyDisplayTuning(call)
                null
            }
            "epd.refreshWithMode" -> respond(result) {
                EpdController.repaintEveryThing(
                    UpdateMode.valueOf(requiredString(call, "mode")),
                )
                null
            }
            "epd.applyGCOnce" -> respond(result) {
                EpdController.applyGCOnce()
                null
            }
            "epd.waitForUpdateFinished" -> respond(result) {
                EpdController.waitForUpdateFinished()
                null
            }
            "epd.holdDisplay" -> respond(result) {
                EpdController.holdDisplay(
                    requiredBoolean(call, "hold"),
                    UpdateMode.valueOf(requiredString(call, "mode")),
                    requiredInt(call, "durationMs"),
                )
                null
            }
            "epd.setViewUpdateMode" -> respond(result) {
                val decorView = requireActivity().window.decorView
                val mode = call.argument<String>("mode")?.let { UpdateMode.valueOf(it) }
                decorView.post {
                    if (mode == null) {
                        EpdController.resetViewUpdateMode(decorView)
                    } else {
                        EpdController.setViewDefaultUpdateMode(decorView, mode)
                    }
                }
                null
            }
            "epd.getScreenMetrics" -> respond(result) { screenMetrics() }
            "epd.getGlobalContrast" -> respond(result) { globalContrast() }
            "epd.setGlobalContrast" -> respond(result) {
                GlobalContrastController.setGlobalContrast(requiredInt(call, "level"))
            }
            "epd.getSystemUpdateMode" -> respond(result) {
                (runCatching { EpdController.getSystemDefaultUpdateMode() }.getOrNull()
                    ?: UpdateMode.None).name
            }
            "epd.setSystemUpdateMode" -> respond(result) {
                EpdController.setSystemDefaultUpdateMode(
                    UpdateMode.valueOf(requiredString(call, "mode")),
                )
                null
            }
            "epd.getAppRefreshMode" -> respond(result) {
                (runCatching { EpdController.getAppScopeRefreshMode() }.getOrNull()
                    ?: UpdateOption.NORMAL).name
            }
            "epd.setAppRefreshMode" -> respond(result) {
                EpdController.setAppScopeRefreshMode(
                    UpdateOption.valueOf(requiredString(call, "option")),
                )
                null
            }
            "epd.setDisplayScheme" -> respond(result) {
                EpdController.setDisplayScheme(requiredInt(call, "scheme"))
                null
            }
            "epd.isDeepGcMode" -> respond(result) {
                runCatching { EpdController.isDeepGcMode(requireActivity().window.decorView) }
                    .getOrDefault(false)
            }
            "epd.useFastScheme" -> respond(result) {
                EpdController.useFastScheme()
                null
            }
            "epd.setTrigger" -> respond(result) {
                EpdController.setTrigger(requiredInt(call, "trigger"))
                null
            }
            "epd.setEpdTurbo" -> respond(result) {
                EpdController.setEpdTurbo(requiredInt(call, "level"))
                null
            }
            "epd.useGCForNewSurface" -> respond(result) {
                EpdController.useGCForNewSurface(requiredBoolean(call, "enabled"))
                null
            }
            "epd.setAutoSyncBufEnable" -> respond(result) {
                EpdController.setAutoSyncBufEnable(requiredBoolean(call, "enabled"))
                null
            }
            "epd.fillWhiteOnWakeup" -> respond(result) {
                EpdController.fillWhiteOnWakeup(
                    requiredBoolean(call, "enabled"),
                    UpdateMode.valueOf(requiredString(call, "mode")),
                )
                null
            }
            "epd.resetEpd" -> respond(result) {
                EpdController.resetEpd(context)
                null
            }
            "epd.gcRefresh" -> {
                val view = requireActivity().window.decorView
                view.post {
                    respond(result) {
                        if (call.argument<Boolean>("regal") == true) {
                            EpdDeviceManager.refreshScreenWithGCIntervalWithRegal(view)
                        } else {
                            EpdDeviceManager.refreshScreenWithGCIntervalWithoutRegal(view)
                        }
                        null
                    }
                }
            }
            "epd.byPass" -> respond(result) {
                EpdController.byPass(requiredInt(call, "value"))
                null
            }
            "epd.resetEpdPost" -> respond(result) {
                EpdController.resetEpdPost()
                null
            }
            "epd.setPainterStyle" -> respond(result) {
                EpdController.setPainterStyle(
                    requiredBoolean(call, "enabled"),
                    Paint.Style.FILL,
                    Paint.Join.ROUND,
                    Paint.Cap.ROUND,
                )
                null
            }
            "epd.setCtpDisableRegion" -> respond(result) {
                applyCtpDisableRegion(call)
                null
            }
            "epd.resetCtpDisableRegion" -> respond(result) {
                when (requiredString(call, "scope")) {
                    "APP" -> EpdController.appResetCTPDisableRegion(context)
                    "SYSTEM" -> EpdController.systemResetCTPDisableRegion(context)
                    else -> throw IllegalArgumentException("Unknown CTP scope")
                }
                null
            }
            "epd.setHandwritingRegionLimit" -> respond(result) {
                val view = requireActivity().window.decorView
                val rects = requiredRects(call, "rects")
                view.post {
                    EpdController.setScreenHandWritingRegionLimit(view, rects)
                }
                null
            }
            "epd.setHandwritingRegionMode" -> respond(result) {
                val view = requireActivity().window.decorView
                val mode = requiredInt(call, "mode")
                view.post { EpdController.setScreenHandWritingRegionMode(view, mode) }
                null
            }
            "epd.setHandwritingRegionExclude" -> respond(result) {
                val view = requireActivity().window.decorView
                val rects = requiredRects(call, "rects")
                view.post { EpdController.setScreenHandWritingRegionExclude(view, rects) }
                null
            }
            "epd.handwritingRepaint" -> respond(result) {
                val view = requireActivity().window.decorView
                val rect = requiredRect(requiredRectMap(call, "rect"))
                view.post { EpdController.handwritingRepaint(view, rect) }
                null
            }
            "epd.setUpdListSize" -> respond(result) {
                EpdController.setUpdListSize(requiredInt(call, "size"))
                null
            }
            "epd.resetUpdListSize" -> respond(result) {
                EpdController.resetUpdListSize()
                null
            }
            "frontLight.getState" -> respond(result) { frontLightState() }
            "frontLight.setValue" -> respond(result) {
                val provider = brightnessProvider(requiredString(call, "channel"))
                val value = requiredInt(call, "value")
                require(value in 0..provider.maxIndex) {
                    "Brightness value must be between 0 and ${provider.maxIndex}."
                }
                provider.setIndex(value)
                null
            }
            "frontLight.toggle" -> respond(result) {
                brightnessProvider(requiredString(call, "channel")).toggle()
                null
            }
            "frontLight.getChannelDetail" -> respond(result) {
                frontLightChannelDetail(requiredString(call, "channel"))
            }
            "frontLight.setChannelValue" -> respond(result) {
                brightnessProvider(requiredString(call, "channel"))
                    .setValue(requiredInt(call, "value"))
            }
            "frontLight.setChannelPower" -> respond(result) {
                val provider = brightnessProvider(requiredString(call, "channel"))
                if (requiredBoolean(call, "on")) provider.open() else provider.close()
            }
            "frontLight.showPanel" -> respond(result) {
                context.sendBroadcast(Intent(ACTION_SHOW_BRIGHTNESS))
                null
            }
            "frontLight.canWriteSettings" -> respond(result) {
                Settings.System.canWrite(context)
            }
            "frontLight.openWriteSettingsPermission" -> respond(result) {
                val intent = Intent(
                    Settings.ACTION_MANAGE_WRITE_SETTINGS,
                    Uri.parse("package:${context.packageName}"),
                )
                startActivity(intent)
                null
            }
            "frontLight.getDetail" -> respond(result) { frontLightDetail() }
            "frontLight.setNaturalBrightness" -> respond(result) {
                FrontLightController.setNaturalBrightness(context, requiredInt(call, "value"))
            }
            "frontLight.adjustBrightness" -> respond(result) {
                val delta = requiredInt(call, "delta")
                if (delta >= 0) {
                    FrontLightController.increaseBrightness(context, delta)
                } else {
                    FrontLightController.decreaseBrightness(context, -delta)
                }
            }
            "frontLight.setWarmLightDeviceValue" -> respond(result) {
                FrontLightController.setWarmLightDeviceValue(context, requiredInt(call, "value"))
            }
            "frontLight.setColdLightDeviceValue" -> respond(result) {
                FrontLightController.setColdLightDeviceValue(context, requiredInt(call, "value"))
            }
            "frontLight.setWarmLightPower" -> respond(result) {
                if (requiredBoolean(call, "on")) {
                    FrontLightController.openWarmLight()
                } else {
                    FrontLightController.closeWarmLight()
                }
            }
            "frontLight.setColdLightPower" -> respond(result) {
                if (requiredBoolean(call, "on")) {
                    FrontLightController.openColdLight()
                } else {
                    FrontLightController.closeColdLight()
                }
            }
            "frontLight.turnOn" -> respond(result) { FrontLightController.turnOn(context) }
            "frontLight.turnOff" -> respond(result) { FrontLightController.turnOff(context) }
            "system.isFullScreen" -> respond(result) {
                DeviceUtils.isFullScreen(requireActivity())
            }
            "system.setFullScreen" -> respond(result) {
                DeviceUtils.setFullScreenOnResume(
                    requireActivity(),
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            "system.openSetting" -> respond(result) {
                openSetting(requiredString(call, "page"))
                null
            }
            "system.openModule" -> respond(result) {
                openModule(call)
                null
            }
            "system.getRotation" -> respond(result) {
                orientationToDegrees(DeviceUtils.getScreenOrientation(requireActivity()))
            }
            "system.setRotation" -> respond(result) {
                RotationUtils.setRequestedOrientation(
                    requireActivity(),
                    degreesToOrientation(requiredInt(call, "degrees")),
                    call.argument<Boolean>("affectSystem") == true,
                    RotationUtils.ROTATE_BY_APP,
                )
                null
            }
            "system.getDisplayRotation" -> respond(result) {
                RotationUtils.getDisplayRotation(context)
            }
            "system.setStatusBarEnabled" -> respond(result) {
                if (requiredBoolean(call, "enabled")) {
                    DeviceUtils.enableStatusBar(context)
                } else {
                    DeviceUtils.disableStatusBar(context)
                }
                null
            }
            "system.showVolumePanel" -> respond(result) {
                DeviceUtils.showSystemVolumeAdjustUI(context)
                null
            }
            "system.followSystemRotation" -> respond(result) {
                RotationUtils.setRequestedOrientationFollowingSystem(
                    context,
                    degreesToOrientation(requiredInt(call, "degrees")),
                    RotationUtils.ROTATE_BY_APP,
                )
                null
            }
            "system.setAppOptimize" -> respond(result) {
                val packageName = requiredString(call, "packageName")
                val fullScreen = requiredBoolean(call, "fullScreen")
                context.sendBroadcast(
                    Intent(ACTION_APP_OPTIMIZE)
                        .putExtra("optimize_fullScreen", fullScreen)
                        .putExtra("optimize_pkgName", packageName),
                )
                null
            }
            "system.setThreePointGestureEnabled" -> respond(result) {
                BroadcastHelper.sendThreePointGestureEnabledBroadcast(
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            "system.sendNoteSplitScreenState" -> respond(result) {
                BroadcastHelper.sendNoteSplitScreenState(requiredBoolean(call, "enabled"))
                null
            }
            "system.sendRefreshLibraryBroadcast" -> respond(result) {
                BroadcastHelper.sendRefreshLibraryBroadcast(
                    context,
                    call.argument<Boolean>("force") == true,
                    call.argument<String>("path").orEmpty(),
                )
                null
            }
            "system.requestNoteKcbData" -> respond(result) {
                BroadcastHelper.sendNoteRequestKCBDataBroadcast()
                null
            }
            "system.getInversion" -> respond(result) {
                runCatching { SystemInversionState().isInversion }.getOrDefault(false)
            }
            "system.setInversion" -> respond(result) {
                val enabled = requiredBoolean(call, "enabled")
                val state = SystemInversionState()
                runCatching {
                    state.javaClass
                        .getMethod("setInversion", java.lang.Boolean.TYPE)
                        .invoke(state, enabled)
                }.getOrThrow()
                null
            }
            "power.acquireWakeLock" -> respond(result) {
                val tag = requiredString(call, "tag")
                val durationMs = call.argument<Number>("durationMs")?.toInt()
                if (durationMs == null) {
                    wakeLockHolder.acquireWakeLock(context, WakeLockHolder.FULL_FLAGS, tag)
                } else {
                    wakeLockHolder.acquireWakeLock(
                        context,
                        WakeLockHolder.FULL_FLAGS,
                        tag,
                        durationMs,
                    )
                }
                null
            }
            "power.releaseWakeLock" -> respond(result) {
                wakeLockHolder.releaseWakeLock()
                null
            }
            "power.isWakeLockHeld" -> respond(result) { wakeLockHolder.isHeld() }
            "power.acquireInfiniteWakeLock" -> respond(result) {
                wakeLockHolder.acquireInfiniteWakeLock(context, WakeLockHolder.FULL_FLAGS)
                null
            }
            "power.forceReleaseWakeLock" -> respond(result) {
                wakeLockHolder.forceReleaseWakeLock()
                null
            }
            "dictionary.query" -> background(result) {
                dictionaryResult(requiredString(call, "keyword"))
            }
            "screenResource.checkFileValid" -> respond(result) {
                ScreenResourceManager.checkFileValid(requiredString(call, "filePath"))
            }
            "screenResource.setImage" -> background(result) {
                setScreenResource(
                    requiredString(call, "resource"),
                    requiredReadableFile(call, "filePath").absolutePath,
                )
            }
            "screenResource.getScreenSaverConfig" -> respond(result) { screenSaverConfig() }
            "screenResource.setAllScreenSaver" -> respond(result) {
                val config = ScreenSaverConfig(
                    requiredString(call, "name"),
                    requiredString(call, "targetFormat"),
                    requiredString(call, "targetDir"),
                    requiredInt(call, "initialNumber"),
                    requiredInt(call, "picRotateDegrees"),
                    0,
                )
                ScreenSaverManager.setAllScreenSaver(context, config)
                null
            }
            "reader.openBook" -> respond(result) {
                openBook(requiredReadableFile(call, "filePath"))
                null
            }
            "reader.queryProgress" -> background(result) {
                queryReaderProgress(requiredReadableFile(call, "filePath"))
            }
            "reader.restartProcess" -> respond(result) {
                val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                manager.killBackgroundProcesses(READER_PACKAGE)
                null
            }
            "eac.getStatus" -> background(result) { eacStatus() }
            "eac.setSupported" -> background(result) {
                SimpleEACManage.getInstance().setSupportEAC(
                    requireActivity(),
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            "eac.setEnabled" -> background(result) {
                SimpleEACManage.getInstance().setAppEACEnable(
                    requireActivity(),
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            "eac.setRefreshConfigEnabled" -> background(result) {
                SimpleEACManage.getInstance().setEACRefreshConfigEnable(
                    requireActivity(),
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            "eac.setFollowSystemRotation" -> background(result) {
                SimpleEACManage.getInstance().setFollowSystemRotation(
                    requireActivity(),
                    requiredBoolean(call, "enabled"),
                )
                null
            }
            else -> return false
        }
        return true
    }

    private fun hardwareStatus(): Map<String, Any> {
        val device = Device.currentDevice()
        val removablePath = runCatching {
            DeviceEnvironment.getRemovableSDCardDirectory()?.absolutePath.orEmpty()
        }.getOrDefault("")
        val externalPath = Environment.getExternalStorageDirectory().absolutePath
        return mapOf(
            "hasWifi" to runCatching { device.hasWifi(context) }.getOrDefault(false),
            "hasBluetooth" to runCatching { device.hasBluetooth(context) }.getOrDefault(false),
            "hasAudio" to runCatching { device.hasAudio(context) }.getOrDefault(false),
            "activePenEnable" to runCatching { device.getActivePenEnable() }.getOrDefault(false),
            "activePenSupported" to runCatching { device.supportActivePen() }.getOrDefault(false),
            "activePenBatteryLevel" to runCatching {
                device.getActivePenBatteryLevel()
            }.getOrDefault(0),
            "activePenMacAddress" to runCatching {
                device.getActivePenMacAddress().orEmpty()
            }.getOrDefault(""),
            "activePenHapticType" to runCatching {
                device.getActivePenHapticType()
            }.getOrDefault(0),
            "activePenHapticStrength" to runCatching {
                device.getActivePenHapticStrength()
            }.getOrDefault(0),
            "penHapticEnabled" to runCatching {
                device.isPenHapticEnabled()
            }.getOrDefault(false),
            "wirelessCharging" to runCatching {
                device.supportWirelessCharging() && device.getWirelessChargingState() > 0
            }.getOrDefault(false),
            "wirelessChargingBatteryLevel" to runCatching {
                device.getWirelessChargingBatteryLevel()
            }.getOrDefault(0),
            "powerSavedMode" to runCatching {
                device.isPowerSavedMode(context)
            }.getOrDefault(false),
            "hallControl" to runCatching { device.isHallControlEnable(context) }
                .getOrDefault(false),
            "touchpadEnable" to runCatching { device.isTouchpadEnable() }.getOrDefault(false),
            "tfCard" to runCatching { device.isTFCard(removablePath) }.getOrDefault(false),
            "usbStorage" to runCatching { device.isUSBStorage(externalPath) }.getOrDefault(false),
            "primaryStorageRemovable" to runCatching {
                device.isPrimaryStorageRemovable(context)
            }.getOrDefault(false),
            "ipAddress" to runCatching { device.getIPAddress(context).orEmpty() }.getOrDefault(""),
            "bluetoothAddress" to runCatching {
                device.getBluetoothAddress().orEmpty()
            }.getOrDefault(""),
            "powerOffTimeout" to runCatching { device.getPowerOffTimeout() }.getOrDefault(0),
            "standbyTimeout" to runCatching { device.getStandbyTimeout() }.getOrDefault(0),
        )
    }

    private fun environmentPaths(): Map<String, String> = mapOf(
        "storageRoot" to runCatching {
            EnvironmentUtil.getStorageRootDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "externalStorage" to runCatching {
            EnvironmentUtil.getExternalStorageDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "removableSdCard" to runCatching {
            EnvironmentUtil.getRemovableSDCardDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "appData" to runCatching {
            EnvironmentUtil.getExternalStorageAppDataDirectory(context.packageName)
                ?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "appFiles" to runCatching {
            EnvironmentUtil.getExternalStorageAppFilesDirectory(context.packageName)
                ?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "appCache" to runCatching {
            EnvironmentUtil.getExternalStorageAppCacheDirectory(context.packageName)
                ?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "download" to runCatching {
            EnvironmentUtil.getExternalStorageDownloadDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "books" to runCatching {
            EnvironmentUtil.getExternalStorageBooksDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "documents" to runCatching {
            EnvironmentUtil.getExternalStorageDocumentDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
    )

    private fun networkStatus(): Map<String, Any> {
        val wifiManager = runCatching {
            context.applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
        }.getOrNull()
        val info = runCatching { wifiManager?.connectionInfo }.getOrNull()
        return mapOf(
            "connected" to runCatching { NetworkUtil.isNetworkConnected(context) }
                .getOrDefault(false),
            "wifiConnected" to runCatching { NetworkUtil.isWiFiConnected(context) }
                .getOrDefault(false),
            "wifiEnabled" to runCatching { NetworkUtil.isWifiEnabled(context) }
                .getOrDefault(false),
            "mobileDataEnabled" to runCatching { NetworkUtil.isMobileDataEnabled(context) }
                .getOrDefault(false),
            "ssid" to runCatching { info?.ssid.orEmpty() }.getOrDefault(""),
            "bssid" to runCatching { info?.bssid.orEmpty() }.getOrDefault(""),
            "macAddress" to runCatching { NetworkUtil.getMacAddress(context).orEmpty() }
                .getOrDefault(""),
            "signalLevel" to runCatching { NetworkUtil.getWifiSignalLevel(context) }
                .getOrDefault(0),
            "linkSpeedMbps" to runCatching { info?.linkSpeed ?: 0 }.getOrDefault(0),
        )
    }

    private fun setLowWorkTimeout(call: MethodCall) {
        val timeout = requiredInt(call, "timeoutMs").toLong()
        when (requiredString(call, "type")) {
            "WIFI" -> DeviceBroadcastHelper.setLowWorkWifiTimeout(context, timeout)
            "BLUETOOTH" -> DeviceBroadcastHelper.setLowWorkBluetoothTimeout(context, timeout)
            "AUDIO" -> DeviceBroadcastHelper.setLowWorkAudioTimeout(context, timeout)
            else -> throw IllegalArgumentException("Unknown low work type")
        }
    }

    private fun firmwareUpdateInfo(): Map<String, Any> {
        val request = FirmwareUpdateRequest(context)
        val firmware = request.execute()
        return mapOf(
            "available" to (firmware != null),
            "valid" to request.isResultFirmwareValid,
            "fingerprint" to firmware?.fingerprint.orEmpty(),
            "url" to firmware?.url.orEmpty(),
            "changeLog" to firmware?.changeLog.orEmpty(),
        )
    }

    private fun frontLightDetail(): Map<String, Any> = mapOf(
        "brightnessMinimum" to runCatching {
            FrontLightController.getBrightnessMinimum(context)
        }.getOrDefault(0),
        "brightnessMaximum" to runCatching {
            FrontLightController.getBrightnessMaximum(context)
        }.getOrDefault(0),
        "brightness" to runCatching { FrontLightController.getBrightness(context) }
            .getOrDefault(0),
        "valueMin" to runCatching { FrontLightController.getMinFrontLightValue(context) }
            .getOrDefault(0),
        "valueMax" to runCatching { FrontLightController.getMaxFrontLightValue(context) }
            .getOrDefault(0),
        "lightOn" to runCatching { FrontLightController.isLightOn(context) }.getOrDefault(false),
        "hasFl" to runCatching { FrontLightController.hasFLBrightness(context) }
            .getOrDefault(false),
        "hasCtm" to runCatching { FrontLightController.hasCTMBrightness(context) }
            .getOrDefault(false),
        "warmLightOn" to runCatching { FrontLightController.isWarmLightOn(context) }
            .getOrDefault(false),
        "coldLightOn" to runCatching { FrontLightController.isColdLightOn(context) }
            .getOrDefault(false),
        "warmConfigValue" to runCatching {
            FrontLightController.getWarmLightConfigValue(context)
        }.getOrDefault(0),
        "coldConfigValue" to runCatching {
            FrontLightController.getColdLightConfigValue(context)
        }.getOrDefault(0),
        "warmValues" to (runCatching { FrontLightController.getWarmLightValues(context) }
            .getOrNull()?.map { it.toInt() } ?: emptyList()),
        "coldValues" to (runCatching { FrontLightController.getColdLightValues(context) }
            .getOrNull()?.map { it.toInt() } ?: emptyList()),
        "valueList" to (runCatching { FrontLightController.getFrontLightValueList(context) }
            .getOrNull()?.map { it.toInt() } ?: emptyList()),
    )

    private fun applyCtpDisableRegion(call: MethodCall) {
        val rects = requiredRects(call, "rects")
        val excluded = requiredRects(call, "excludeRects")
        when (requiredString(call, "scope")) {
            "APP" -> if (excluded.isEmpty()) {
                EpdController.setAppCTPDisableRegion(context, rects)
            } else {
                EpdController.setAppCTPDisableRegion(context, rects, excluded)
            }
            "SYSTEM" -> EpdController.setSystemCTPDisableRegion(context)
            else -> throw IllegalArgumentException("Unknown CTP scope")
        }
    }

    private fun requiredRect(map: Map<*, *>): Rect = Rect(
        (map["left"] as? Number)?.toInt() ?: 0,
        (map["top"] as? Number)?.toInt() ?: 0,
        (map["right"] as? Number)?.toInt() ?: 0,
        (map["bottom"] as? Number)?.toInt() ?: 0,
    )

    private fun requiredRectMap(call: MethodCall, name: String): Map<*, *> =
        call.argument<Map<*, *>>(name)
            ?: throw IllegalArgumentException("Missing argument: $name")

    private fun requiredRects(call: MethodCall, name: String): Array<Rect> =
        call.argument<List<*>>(name).orEmpty().map { item ->
            @Suppress("UNCHECKED_CAST")
            requiredRect(item as? Map<*, *> ?: emptyMap<Any?, Any?>())
        }.toTypedArray()

    private fun screenSaverConfig(): Map<String, Any> {
        val config = ScreenSaverManager.getScreenSaverConfig()
            ?: throw UnsupportedOperationException("Screen saver is not configured on this device.")
        fun field(name: String): Any? = runCatching {
            config.javaClass.getDeclaredField(name).apply { isAccessible = true }.get(config)
        }.getOrNull()
        fun stringField(name: String): String = field(name) as? String ?: ""
        return mapOf(
            "name" to stringField("screenSaverName"),
            "targetFormat" to stringField("targetFormat"),
            "targetDir" to stringField("targetDir"),
            "initialNumber" to (field("screenSaverInitialNumber") as? Int ?: 0),
            "picRotateDegrees" to (field("picRotateDegrees") as? Int ?: 0),
            "sourcePicPath" to stringField("sourcePicPathString"),
            "targetPicPath" to stringField("targetPicPathString"),
            "fullScreenPhysicalHeight" to (field("fullScreenPhysicalHeight") as? Int ?: 0),
            "fullScreenPhysicalWidth" to (field("fullScreenPhysicalWidth") as? Int ?: 0),
            "convertToGrayScale" to (field("convertToGrayScale") as? Boolean ?: false),
        )
    }

    private fun epdStatus(): Map<String, Any> = mapOf(
        "supportRegal" to runCatching { EpdController.supportRegal() }.getOrDefault(false),
        "regalEnabled" to runCatching { EpdController.isRegalEnabled() }.getOrDefault(false),
        "usingRegal" to runCatching {
            EpdDeviceManager.isUsingRegal(context)
        }.getOrDefault(false),
        "nightModeSupported" to runCatching {
            EpdController.isSupportNightMode()
        }.getOrDefault(false),
        "inFastMode" to runCatching { EpdController.isInFastMode() }.getOrDefault(false),
        "inSystemFastMode" to runCatching {
            EpdController.inSystemFastMode()
        }.getOrDefault(false),
        "ctpPowerOn" to runCatching { EpdController.isCTPPowerOn() }.getOrDefault(false),
        "emtpPowerOn" to runCatching { EpdController.isEMTPPowerOn() }.getOrDefault(false),
        "gcInterval" to runCatching { EpdDeviceManager.getGcInterval() }.getOrDefault(0),
    )

    private fun setEpdFeature(call: MethodCall) {
        fun decorView() = requireActivity().window.decorView
        val enabled = requiredBoolean(call, "enabled")
        val feature = requiredString(call, "feature")
        when (feature) {
            "REGAL" -> if (enabled) EpdController.enableRegal() else EpdController.disableRegal()
            "NIGHT_MODE" ->
                if (enabled) EpdController.enableNightMode() else EpdController.disableNightMode()
            "COLOR_ADJUST" ->
                if (enabled) EpdController.enableColorAdjust() else EpdController.disableColorAdjust()
            "COLOR_CU" ->
                if (enabled) EpdController.enableColorCU() else EpdController.disableColorCU()
            "SYSTEM_FAST_MODE" -> EpdController.applySystemFastMode(enabled)
            "CTP_POWER" -> EpdController.powerCTP(enabled)
            "EMTP_POWER" -> EpdController.powerEMTP(enabled)
            "A2_FOR_VIEW" -> if (enabled) {
                EpdController.enableA2ForSpecificView(decorView())
            } else {
                EpdController.disableA2ForSpecificView(decorView())
            }
            "SCRIBBLE_MODE" -> if (enabled) {
                EpdController.enterScribbleMode(decorView())
            } else {
                EpdController.leaveScribbleMode(decorView())
            }
            "SCREEN_HAND_WRITING" -> if (enabled) {
                EpdDeviceManager.startScreenHandWriting(decorView())
            } else {
                EpdDeviceManager.stopScreenHandWriting(decorView())
            }
            else -> throw IllegalArgumentException("Unknown EPD feature: $feature")
        }
    }

    private fun applyDisplayTuning(call: MethodCall) {
        call.argument<Number>("colorFilter")?.let { EpdController.applyColorFilter(it.toInt()) }
        call.argument<Number>("monoLevel")?.let { EpdController.applyMonoLevel(it.toInt()) }
        val gammaEnabled = call.argument<Boolean>("gammaEnabled")
        val gammaValue = call.argument<Number>("gammaValue")?.toInt()
        if (gammaEnabled != null && gammaValue != null) {
            EpdController.applyGammaCorrection(gammaEnabled, gammaValue)
        }
    }

    private fun screenMetrics(): Map<String, Any> {
        val values = FloatArray(9)
        runCatching {
            EpdController.getRawTouchPointToScreenMatrix()?.getValues(values)
        }
        return mapOf(
            "epdWidth" to runCatching { EpdController.getEpdWidth() }.getOrDefault(0f),
            "epdHeight" to runCatching { EpdController.getEpdHeight() }.getOrDefault(0f),
            "touchWidth" to runCatching { EpdController.getTouchWidth() }.getOrDefault(0f),
            "touchHeight" to runCatching { EpdController.getTouchHeight() }.getOrDefault(0f),
            "rawTouchMatrix" to values.map { it.toDouble() },
        )
    }

    private fun globalContrast(): Map<String, Any> = mapOf(
        "level" to runCatching {
            GlobalContrastController.getGlobalContrast()
        }.getOrDefault(0),
        "maxLevel" to runCatching {
            GlobalContrastController.getMaxContrastLevel()
        }.getOrDefault(0),
        "highContrastEnabled" to runCatching {
            GlobalContrastController.isHighContrastEnabled()
        }.getOrDefault(false),
    )

    private fun frontLightChannelDetail(channel: String): Map<String, Any> {
        val provider = brightnessProvider(channel)
        return mapOf(
            "type" to provider.type,
            "value" to (provider.value ?: 0),
            "values" to (provider.values ?: emptyList<Int>()),
            "index" to (provider.index ?: 0),
            "maxIndex" to provider.maxIndex,
            "isOn" to provider.isLightOn,
        )
    }

    private fun deviceStatus(): Map<String, Any> = mapOf(
        "serial" to runCatching { DeviceUtils.getDeviceSerial(context).orEmpty() }.getOrDefault(""),
        "cpuId" to runCatching { DeviceUtils.getCpuId().orEmpty() }.getOrDefault(""),
        "uniqueId" to runCatching {
            DeviceUtils.getDeviceUniqueId(context).orEmpty()
        }.getOrDefault(""),
        "applicationName" to runCatching {
            DeviceUtils.getApplicationName(context).orEmpty()
        }.getOrDefault(""),
        "applicationFingerprint" to runCatching {
            DeviceUtils.getApplicationFingerprint(context).orEmpty()
        }.getOrDefault(""),
        "batteryPercent" to runCatching {
            DeviceUtils.getBatteryPercentLevel(context)
        }.getOrDefault(0),
        "densityDpi" to runCatching { DeviceUtils.getDensityDPI(context) }.getOrDefault(0f),
        "statusBarHeight" to runCatching {
            DeviceUtils.getStatusBarHeight(context)
        }.getOrDefault(0),
        "isInteractive" to runCatching {
            DeviceUtils.isDeviceInteractive(context)
        }.getOrDefault(false),
        "isLandscape" to runCatching {
            DeviceUtils.isDeviceInLandscapeOrientation(context)
        }.getOrDefault(false),
        "autoRotationEnabled" to runCatching {
            DeviceUtils.isAutoRotationEnable(context)
        }.getOrDefault(false),
        "multiWindow" to runCatching {
            DeviceUtils.isSystemInMultiWindowMode(context)
        }.getOrDefault(false),
        "fingerprintSupported" to runCatching {
            DeviceUtils.isSupportFingerpoint(context)
        }.getOrDefault(false),
    )

    private fun capabilities(): Map<String, Any> {
        val onyx = isOnyxDevice()
        val brightnessType = runCatching {
            BrightnessController.getBrightnessType(context).name
        }.getOrDefault("NONE")
        return mapOf(
            "isOnyxDevice" to onyx,
            "supportsEpd" to onyx,
            "supportsPen" to (onyx && classExists("com.onyx.android.sdk.pen.TouchHelper")),
            "supportsFrontLight" to (brightnessType != "NONE"),
            "supportsWarmAndColdLight" to
                (brightnessType == "WARM_AND_COLD" || brightnessType == "CTM"),
            "supportsEac" to
                (onyx && classExists("com.onyx.android.sdk.api.device.eac.SimpleEACManage")),
            "supportsHighContrast" to runCatching {
                SystemPropertiesUtil.isPhone() || SystemPropertiesUtil.isTablet()
            }.getOrDefault(false),
            "supportsWallpaper" to runCatching {
                ScreenResourceManager.supportWallpaperSetting()
            }.getOrDefault(false),
            "supportsShutdownImage" to runCatching {
                ScreenResourceManager.supportShutdownSetting()
            }.getOrDefault(false),
            "isReaderInstalled" to
                isComponentAvailable(ComponentName(READER_PACKAGE, READER_ACTIVITY)),
            "isSystemLauncherInstalled" to
                isComponentAvailable(ComponentName(ONYX_PACKAGE, ONYX_MAIN_ACTIVITY)),
            "isSettingsComponentAvailable" to
                isComponentAvailable(ComponentName(ONYX_PACKAGE, ONYX_SETTINGS_ACTIVITY)),
        )
    }

    private fun deviceInfo(): Map<String, Any> = mapOf(
        "manufacturer" to Build.MANUFACTURER,
        "brand" to Build.BRAND,
        "model" to Build.MODEL,
        "device" to Build.DEVICE,
        "product" to Build.PRODUCT,
        "androidRelease" to Build.VERSION.RELEASE,
        "sdkInt" to Build.VERSION.SDK_INT,
        "packageName" to context.packageName,
    )

    @Suppress("DEPRECATION")
    private fun storageInfo(): Map<String, String> = mapOf(
        "externalStoragePath" to Environment.getExternalStorageDirectory().absolutePath,
        "externalStorageState" to Environment.getExternalStorageState(),
        "removableSdCardPath" to runCatching {
            DeviceEnvironment.getRemovableSDCardDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "storageRootPath" to runCatching {
            DeviceEnvironment.getStorageRootDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
        "sdkExternalStoragePath" to runCatching {
            DeviceEnvironment.getExternalStorageDirectory()?.absolutePath.orEmpty()
        }.getOrDefault(""),
    )

    private fun refreshView(result: MethodChannel.Result, regal: Boolean) {
        val view = requireActivity().window.decorView
        view.post {
            respond(result) {
                if (regal) {
                    EpdDeviceManager.applyWithGCIntervalWitRegal(view, true)
                } else {
                    EpdDeviceManager.applyWithGCIntervalWithoutRegal(view)
                }
                null
            }
        }
    }

    private fun setAppUpdateMode(mode: String) {
        EpdController.clearAppScopeUpdate()
        when (mode) {
            "ANIMATION_X" -> EpdController.applyAppScopeUpdate(
                TAG,
                true,
                true,
                UpdateMode.ANIMATION_X,
                Int.MAX_VALUE,
            )
            "A2" -> EpdController.applyAppScopeUpdate(
                TAG,
                true,
                true,
                UpdateMode.ANIMATION_QUALITY,
                Int.MAX_VALUE,
            )
            "DU" -> EpdController.applyAppScopeUpdate(
                TAG,
                true,
                true,
                UpdateMode.DU_QUALITY,
                Int.MAX_VALUE,
            )
            "NORMAL" -> EpdController.applyAppScopeUpdate(
                TAG,
                false,
                true,
                UpdateMode.None,
                Int.MAX_VALUE,
            )
            else -> throw IllegalArgumentException("Unknown app update mode: $mode")
        }
    }

    private fun frontLightState(): Map<String, Any> {
        val type = BrightnessController.getBrightnessType(context).name
        val channels = when (type) {
            "FL" -> listOf("FL")
            "WARM_AND_COLD" -> listOf("WARM", "COLD")
            "CTM" -> listOf("CTM_BRIGHTNESS", "CTM_TEMPERATURE")
            else -> emptyList()
        }
        return mapOf(
            "type" to type,
            "channels" to channels.map { channel ->
                val provider = brightnessProvider(channel)
                mapOf(
                    "channel" to channel,
                    "value" to provider.index,
                    "max" to provider.maxIndex,
                    "isOn" to provider.isLightOn,
                )
            },
        )
    }

    private fun brightnessProvider(channel: String): BaseBrightnessProvider {
        val type = when (channel) {
            "FL" -> BaseDevice.LIGHT_TYPE_FL
            "WARM" -> BaseDevice.LIGHT_TYPE_CTM_WARM
            "COLD" -> BaseDevice.LIGHT_TYPE_CTM_COLD
            "CTM_BRIGHTNESS" -> BaseDevice.LIGHT_TYPE_CTM_BRIGHTNESS
            "CTM_TEMPERATURE" -> BaseDevice.LIGHT_TYPE_CTM_TEMPERATURE
            else -> throw IllegalArgumentException("Unknown front light channel: $channel")
        }
        return BrightnessController.getBrightnessProvider(context, type)
            ?: throw UnsupportedOperationException("Front light channel $channel is unavailable.")
    }

    private fun openSetting(page: String) {
        val action = when (page) {
            "NETWORK" -> "onyx.settings.action.network"
            "DATE_TIME" -> "onyx.settings.action.datetime"
            else -> throw IllegalArgumentException("Unknown settings page: $page")
        }
        val explicit = Intent(action).setComponent(
            ComponentName(ONYX_PACKAGE, ONYX_SETTINGS_ACTIVITY),
        )
        if (isLaunchable(explicit)) {
            startActivity(explicit)
            return
        }
        // Component names vary by firmware; fall back to resolving by action.
        val implicit = Intent(action)
        if (isLaunchable(implicit)) {
            startActivity(implicit)
            return
        }
        throw IllegalStateException(
            "未找到文石系统设置页面（$action），请确认设备已安装文石系统桌面",
        )
    }

    private fun openModule(call: MethodCall) {
        val module = requiredString(call, "module")
        val jumpPath = when (module) {
            "OPEN_NOTE" -> call.argument<String>("noteRoute")
            "OPEN_STORAGE" -> call.argument<String>("path")
            else -> null
        }
        val payload = JSONObject().put("action", module)
        if (!jumpPath.isNullOrBlank()) payload.put("jumpPath", jumpPath)
        val intent = Intent().setComponent(
            ComponentName(ONYX_PACKAGE, ONYX_MAIN_ACTIVITY),
        ).putExtra("json", payload.toString())
        if (!isLaunchable(intent)) {
            throw IllegalStateException(
                "未找到文石系统桌面（$ONYX_PACKAGE/$ONYX_MAIN_ACTIVITY），" +
                    "请确认设备为文石设备且系统桌面未被卸载",
            )
        }
        startActivity(intent)
    }

    private fun dictionaryResult(keyword: String): Map<String, Any?> {        val query = DictionaryUtil.queryKeyWord(context, keyword)
        val entries = query.list.orEmpty().map { entry ->
            mapOf(
                "state" to entry.state,
                "dictionaryName" to entry.dictName,
                "keyword" to entry.keyword,
                "explanation" to entry.explanation,
            )
        }
        return mapOf("state" to query.state, "entries" to entries)
    }

    private fun setScreenResource(resource: String, filePath: String): Boolean = when (resource) {
        "SCREENSAVER" -> ScreenResourceManager.setScreensaver(context, filePath, true)
        "SHUTDOWN" -> ScreenResourceManager.setShutdown(context, filePath, true)
        "WALLPAPER" -> ScreenResourceManager.setWallpaper(context, filePath, true)
        else -> throw IllegalArgumentException("Unknown screen resource: $resource")
    }

    private fun openBook(file: File) {
        val uri = androidx.core.content.FileProvider.getUriForFile(
            context,
            "${context.packageName}.onyx.fileprovider",
            file,
        )
        val intent = Intent(Intent.ACTION_VIEW)
            .setComponent(ComponentName(READER_PACKAGE, READER_ACTIVITY))
            .setData(uri)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
        if (!isLaunchable(intent)) {
            throw IllegalStateException(
                "未找到文石阅读器（$READER_PACKAGE/$READER_ACTIVITY），" +
                    "请确认设备已安装 NeoReader",
            )
        }
        startActivity(intent)
    }

    private fun queryReaderProgress(file: File): String {
        val uri = Uri.parse(READER_PROVIDER)
        val md5 = FileUtils.computeMD5(file)
        context.contentResolver.query(
            uri,
            arrayOf("progress"),
            "hashTag = ? or nativeAbsolutePath = ?",
            arrayOf(md5, file.absolutePath),
            null,
        ).use { cursor ->
            return if (cursor != null && cursor.moveToFirst()) cursor.getString(0).orEmpty() else ""
        }
    }

    private fun eacStatus(): Map<String, Boolean> {
        val packageName = context.packageName
        val manager = SimpleEACManage.getInstance()
        return mapOf(
            "supported" to manager.isSupportEAC(packageName),
            "enabled" to manager.isAppEACEnabled(packageName),
            "hookEpdc" to manager.isHookEpdc(packageName),
            "refreshConfigEnabled" to manager.isEACRefreshConfigEnable(packageName),
            "followSystemRotation" to manager.isFollowSystemRotation(packageName),
        )
    }

    /**
     * Check whether an Intent can be launched.
     *
     * Android 11+ package visibility can make an explicit Intent with an installed but
     * invisible component throw ActivityNotFoundException. Probe before startActivity so
     * callers get a clear reason instead of a raw exception.
     *
     * Explicit components are checked for presence only; non-exported components are left
     * to startActivity to throw SecurityException, avoiding a false not-found. Implicit
     * Intents are resolved by the system.
     */
    private fun isLaunchable(intent: Intent): Boolean {
        val component = intent.component
        return if (component != null) {
            isComponentAvailable(component)
        } else {
            resolveActivity(intent) != null
        }
    }

    private fun resolveActivity(intent: Intent): android.content.pm.ResolveInfo? {
        val flags = PackageManager.MATCH_DEFAULT_ONLY
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.packageManager.resolveActivity(
                intent,
                PackageManager.ResolveInfoFlags.of(flags.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            context.packageManager.resolveActivity(intent, flags)
        }
    }

    private fun isComponentAvailable(component: ComponentName): Boolean = runCatching {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.packageManager.getActivityInfo(
                component,
                PackageManager.ComponentInfoFlags.of(0),
            )
        } else {
            @Suppress("DEPRECATION")
            context.packageManager.getActivityInfo(component, 0)
        }
    }.isSuccess

    private fun startActivity(intent: Intent) {
        try {
            val activity = activityProvider()
            if (activity != null) {
                activity.startActivity(intent)
            } else {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(intent)
            }
        } catch (notFound: ActivityNotFoundException) {
            throw IllegalStateException(
                "未找到目标组件（${intent.component ?: intent.action}），" +
                    "请确认设备已安装对应文石应用",
                notFound,
            )
        } catch (denied: SecurityException) {
            throw IllegalStateException(
                "目标组件（${intent.component ?: intent.action}）未授权访问，" +
                    "该功能可能需要系统签名或系统级权限",
                denied,
            )
        }
    }

    private fun requireActivity(): Activity = activityProvider()
        ?: throw IllegalStateException("This operation requires an attached Android Activity.")

    private fun requiredString(call: MethodCall, name: String): String =
        call.argument<String>(name)?.takeIf { it.isNotBlank() }
            ?: throw IllegalArgumentException("Missing argument: $name")

    private fun requiredBoolean(call: MethodCall, name: String): Boolean =
        call.argument<Boolean>(name)
            ?: throw IllegalArgumentException("Missing argument: $name")

    private fun requiredInt(call: MethodCall, name: String): Int =
        call.argument<Number>(name)?.toInt()
            ?: throw IllegalArgumentException("Missing argument: $name")

    private fun requiredReadableFile(call: MethodCall, name: String): File {
        val file = File(requiredString(call, name))
        require(file.exists() && file.isFile && file.canRead()) {
            "File does not exist or is not readable: ${file.absolutePath}"
        }
        return file
    }

    private fun isOnyxDevice(): Boolean = listOf(
        Build.MANUFACTURER,
        Build.BRAND,
        Build.PRODUCT,
    ).any { it.contains("onyx", ignoreCase = true) || it.contains("boox", ignoreCase = true) }

    private fun classExists(name: String): Boolean = runCatching {
        Class.forName(name)
    }.isSuccess

    private fun orientationToDegrees(orientation: Int): Int = when (orientation) {
        ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE -> 90
        ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT -> 180
        ActivityInfo.SCREEN_ORIENTATION_REVERSE_LANDSCAPE -> 270
        else -> 0
    }

    private fun degreesToOrientation(degrees: Int): Int = when (degrees) {
        0 -> ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        90 -> ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE
        180 -> ActivityInfo.SCREEN_ORIENTATION_REVERSE_PORTRAIT
        270 -> ActivityInfo.SCREEN_ORIENTATION_REVERSE_LANDSCAPE
        else -> throw IllegalArgumentException("Rotation must be 0, 90, 180 or 270.")
    }

    private inline fun respond(result: MethodChannel.Result, block: () -> Any?) {
        try {
            result.success(block())
        } catch (throwable: Throwable) {
            sendError(result, throwable)
        }
    }

    private fun background(result: MethodChannel.Result, block: () -> Any?) {
        executor.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (throwable: Throwable) {
                mainHandler.post { sendError(result, throwable) }
            }
        }
    }

    private fun sendError(result: MethodChannel.Result, throwable: Throwable) {
        val code = when (throwable) {
            is IllegalArgumentException -> "invalid_argument"
            is IllegalStateException -> "no_activity"
            is SecurityException -> "permission_denied"
            is UnsupportedOperationException -> "unsupported"
            else -> "onyx_sdk_error"
        }
        result.error(
            code,
            throwable.message ?: throwable.javaClass.simpleName,
            throwable.javaClass.name,
        )
    }

    companion object {
        private const val TAG = "onyx_device_plugin"
        private const val ACTION_SHOW_BRIGHTNESS = "action.show.brightness.dialog"
        private const val ACTION_APP_OPTIMIZE = "com.onyx.app.optimize.setting"
        private const val ONYX_PACKAGE = "com.onyx"
        private const val ONYX_SETTINGS_ACTIVITY =
            "com.onyx.common.setting.ui.SettingContainerActivity"
        private const val ONYX_MAIN_ACTIVITY = "com.onyx.main.ui.MainActivity"
        private const val READER_PACKAGE = "com.onyx.kreader"
        private const val READER_ACTIVITY = "com.onyx.kreader.ui.ReaderHomeActivity"
        private const val READER_PROVIDER =
            "content://com.onyx.content.database.ContentProvider/Metadata"
    }
}
