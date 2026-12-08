package com.noob_coder.onyx_device_plugin

import android.app.Activity
import android.content.Context
import android.os.Build
import com.onyx.android.sdk.rx.RxBaseAction
import com.onyx.android.sdk.rx.RxManager
import com.onyx.android.sdk.utils.ResManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import org.lsposed.hiddenapibypass.HiddenApiBypass

class OnyxDevicePlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    ActivityAware {
    private var channel: MethodChannel? = null
    private var activity: Activity? = null
    private var apiHandler: OnyxApiHandler? = null
    private lateinit var applicationContext: Context
    private lateinit var executor: ExecutorService

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        executor = Executors.newSingleThreadExecutor()
        initializeSdk(applicationContext)
        apiHandler = OnyxApiHandler(applicationContext, { activity }, executor)
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
        binding.platformViewRegistry.registerViewFactory(
            PEN_VIEW_TYPE,
            OnyxPenViewFactory(binding.binaryMessenger),
        )
        binding.platformViewRegistry.registerViewFactory(
            WEB_VIEW_TYPE,
            OnyxWebViewFactory(binding.binaryMessenger),
        )
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "getPlatformVersion") {
            result.success("Android ${Build.VERSION.RELEASE}")
            return
        }
        if (apiHandler?.handle(call, result) != true) {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        apiHandler = null
        if (::executor.isInitialized) executor.shutdownNow()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    private fun initializeSdk(context: Context) {
        runCatching { RxManager.Builder.initAppContext(context) }
        runCatching { ResManager.init(context) }
        runCatching { RxBaseAction.init(context) }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            runCatching { HiddenApiBypass.addHiddenApiExemptions("") }
        }
    }

    companion object {
        private const val CHANNEL_NAME = "onyx_device_plugin"
        private const val PEN_VIEW_TYPE = "onyx_device_plugin/pen_view"
        private const val WEB_VIEW_TYPE = "onyx_device_plugin/web_view"
    }
}
