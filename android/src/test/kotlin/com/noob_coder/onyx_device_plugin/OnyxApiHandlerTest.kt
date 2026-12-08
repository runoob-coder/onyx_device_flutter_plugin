package com.noob_coder.onyx_device_plugin

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.mockito.ArgumentMatchers.any
import org.mockito.ArgumentMatchers.anyString
import org.mockito.ArgumentMatchers.eq
import org.mockito.Mockito
import java.util.concurrent.ExecutorService
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/**
 * Main-channel dispatch and error contracts on a plain JVM.
 *
 * Android UI and hardware branches are covered by integration tests on a device;
 * only paths that need no Looper or device state are asserted here.
 */
internal class OnyxApiHandlerTest {
    private fun newHandler(): OnyxApiHandler = OnyxApiHandler(
        Mockito.mock(Context::class.java),
        { null },
        Mockito.mock(ExecutorService::class.java),
    )

    private fun newResult(): MethodChannel.Result =
        Mockito.mock(MethodChannel.Result::class.java)

    private fun assertInvalidArgument(call: MethodCall) {
        assertHandledWithError(call, "invalid_argument")
    }

    private fun assertHandledWithError(call: MethodCall, code: String) {
        val result = newResult()
        assertTrue(newHandler().handle(call, result))
        Mockito.verify(result).error(eq(code), anyString(), anyString())
    }

    @Test
    fun unknownMethod_isNotHandled() {
        val result = newResult()
        assertFalse(newHandler().handle(MethodCall("unknown.method", null), result))
        Mockito.verifyNoInteractions(result)
    }

    @Test
    fun getPlatformVersion_isHandledByThePluginNotTheApiHandler() {
        val result = newResult()
        assertFalse(newHandler().handle(MethodCall("getPlatformVersion", null), result))
        Mockito.verifyNoInteractions(result)
    }

    @Test
    fun missingRequiredString_reportsInvalidArgument() {
        assertInvalidArgument(MethodCall("frontLight.setValue", null))
        assertInvalidArgument(MethodCall("device.getSystemProperty", null))
        assertInvalidArgument(MethodCall("device.getSystemConfig", null))
        assertInvalidArgument(MethodCall("system.setAppOptimize", null))
        assertInvalidArgument(MethodCall("system.setInversion", null))
        assertInvalidArgument(MethodCall("epd.setAppRefreshMode", null))
        assertInvalidArgument(MethodCall("screenResource.setAllScreenSaver", null))
        assertInvalidArgument(MethodCall("reader.openBook", null))
    }

    @Test
    fun missingRequiredBooleanAndInt_reportsInvalidArgument() {
        assertInvalidArgument(MethodCall("epd.setGcInterval", null))
        assertInvalidArgument(MethodCall("epd.holdDisplay", null))
        assertInvalidArgument(MethodCall("epd.setDitherEnabled", null))
        assertInvalidArgument(MethodCall("epd.setEpdTurbo", null))
        assertInvalidArgument(MethodCall("epd.setUpdListSize", null))
        assertInvalidArgument(MethodCall("device.setWifiEnabled", null))
        assertInvalidArgument(MethodCall("frontLight.setNaturalBrightness", null))
    }

    @Test
    fun activityBoundCommand_reportsNoActivityBeforeAttachment() {
        val result = newResult()
        assertTrue(newHandler().handle(MethodCall("system.setRotation", null), result))
        Mockito.verify(result).error(
            eq("no_activity"),
            anyString(),
            anyString(),
        )
    }

    @Test
    fun emptyArgumentsMap_isTreatedAsMissingArguments() {
        assertInvalidArgument(MethodCall("system.setAppOptimize", emptyMap<String, Any?>()))
    }

    @Test
    fun broadcastOnlyCommand_succeedsWithoutAndroidLooper() {
        val result = newResult()
        assertTrue(newHandler().handle(MethodCall("frontLight.showPanel", null), result))
        Mockito.verify(result).success(Mockito.isNull())
    }

    @Test
    fun backgroundCommands_areHandledWithoutExecutingTheExecutor() {
        val result = newResult()
        assertTrue(newHandler().handle(MethodCall("dictionary.query", null), result))
        assertTrue(newHandler().handle(MethodCall("device.getFirmwareInfo", null), result))
        assertTrue(newHandler().handle(MethodCall("device.checkFirmwareUpdate", null), result))
        assertTrue(newHandler().handle(MethodCall("eac.getStatus", null), result))
        Mockito.verifyNoInteractions(result)
    }

    @Test
    fun knownCommands_returnTrue() {
        val result = newResult()
        assertTrue(newHandler().handle(MethodCall("device.getInfo", null), result))
        Mockito.verify(result).success(any())
    }

    @Test
    fun newMissingArguments_reportsInvalidArgument() {
        assertInvalidArgument(MethodCall("device.getSystemConfig", null))
        assertInvalidArgument(MethodCall("device.setSystemConfig", null))
        assertInvalidArgument(MethodCall("device.setPowerOffTimeout", null))
        assertInvalidArgument(MethodCall("device.setStandbyTimeout", null))
        assertInvalidArgument(MethodCall("device.setLowWorkTimeout", null))
        assertInvalidArgument(MethodCall("device.setStandbyByPowerButton", null))
        assertInvalidArgument(MethodCall("epd.setDisplayScheme", null))
        assertInvalidArgument(MethodCall("epd.setTrigger", null))
        assertInvalidArgument(MethodCall("epd.setEpdTurbo", null))
        assertInvalidArgument(MethodCall("epd.useGCForNewSurface", null))
        assertInvalidArgument(MethodCall("epd.setAutoSyncBufEnable", null))
        assertInvalidArgument(MethodCall("epd.fillWhiteOnWakeup", null))
        assertInvalidArgument(MethodCall("epd.byPass", null))
        assertInvalidArgument(MethodCall("epd.setPainterStyle", null))
        assertInvalidArgument(MethodCall("epd.setCtpDisableRegion", null))
        assertInvalidArgument(MethodCall("epd.resetCtpDisableRegion", null))
        assertInvalidArgument(MethodCall("epd.setUpdListSize", null))
        assertInvalidArgument(MethodCall("frontLight.adjustBrightness", null))
        assertInvalidArgument(MethodCall("frontLight.setWarmLightDeviceValue", null))
        assertInvalidArgument(MethodCall("frontLight.setColdLightDeviceValue", null))
        assertInvalidArgument(MethodCall("frontLight.setWarmLightPower", null))
        assertInvalidArgument(MethodCall("frontLight.setColdLightPower", null))
    }

    @Test
    fun invalidEnumValues_reportInvalidArgument() {
        assertInvalidArgument(
            MethodCall(
                "epd.setSystemUpdateMode",
                mapOf("mode" to "NOT_A_MODE"),
            ),
        )
        assertInvalidArgument(
            MethodCall(
                "epd.setAppRefreshMode",
                mapOf("option" to "NOT_AN_OPTION"),
            ),
        )
        assertInvalidArgument(
            MethodCall(
                "epd.fillWhiteOnWakeup",
                mapOf("enabled" to true, "mode" to "NOT_A_MODE"),
            ),
        )
    }

    @Test
    fun invalidCtpScopeAndMalformedRects_reportInvalidArgument() {
        assertInvalidArgument(
            MethodCall(
                "epd.setCtpDisableRegion",
                mapOf("scope" to "DEVICE", "rects" to emptyList<Any>()),
            ),
        )
        assertInvalidArgument(
            MethodCall("epd.resetCtpDisableRegion", mapOf("scope" to "DEVICE")),
        )
        assertInvalidArgument(
            MethodCall(
                "device.setLowWorkTimeout",
                mapOf("type" to "USB", "timeoutMs" to 10),
            ),
        )
    }

    @Test
    fun activityBoundAdvancedCommands_reportNoActivity() {
        val result = newResult()
        assertTrue(newHandler().handle(MethodCall("epd.setHandwritingRegionLimit", null), result))
        assertTrue(newHandler().handle(MethodCall("epd.setHandwritingRegionMode", null), result))
        assertTrue(newHandler().handle(MethodCall("epd.handwritingRepaint", null), result))
        Mockito.verify(result, Mockito.times(3)).error(
            eq("no_activity"),
            anyString(),
            anyString(),
        )
    }

    @Test
    fun sdkReadCommands_areDispatchedEvenWhenSdkIsUnavailable() {
        val result = newResult()
        assertTrue(newHandler().handle(MethodCall("device.getHardwareStatus", null), result))
        assertTrue(newHandler().handle(MethodCall("device.getEnvironmentPaths", null), result))
        assertTrue(newHandler().handle(MethodCall("device.getNetworkStatus", null), result))
        assertTrue(newHandler().handle(MethodCall("frontLight.getDetail", null), result))
        assertTrue(newHandler().handle(MethodCall("system.getInversion", null), result))
        assertTrue(newHandler().handle(MethodCall("epd.getSystemUpdateMode", null), result))
        assertTrue(newHandler().handle(MethodCall("epd.getAppRefreshMode", null), result))
        assertTrue(newHandler().handle(MethodCall("epd.isDeepGcMode", null), result))
    }
}
