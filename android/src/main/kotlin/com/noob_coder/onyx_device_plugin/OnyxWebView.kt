package com.noob_coder.onyx_device_plugin

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Color
import android.graphics.Rect
import android.os.Handler
import android.os.Looper
import android.view.View
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebView
import android.webkit.WebViewClient
import com.onyx.android.sdk.api.device.epd.EpdController
import com.onyx.android.sdk.data.note.TouchPoint
import com.onyx.android.sdk.pen.RawInputCallback
import com.onyx.android.sdk.pen.TouchHelper
import com.onyx.android.sdk.pen.data.TouchPointList
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.util.Collections

internal class OnyxWebViewFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        OnyxNativeWebView(context, messenger, viewId, args as? Map<*, *>)
}

@SuppressLint("SetJavaScriptEnabled")
private class OnyxNativeWebView(
    context: Context,
    messenger: BinaryMessenger,
    viewId: Int,
    creationParams: Map<*, *>?,
) : PlatformView, MethodChannel.MethodCallHandler {
    private val webView = WebView(context)
    private val channel = MethodChannel(messenger, "onyx_device_plugin/web_view_$viewId")
    private val mainHandler = Handler(Looper.getMainLooper())
    private val strokePoints = Collections.synchronizedList(mutableListOf<TouchPoint>())

    private var touchHelper: TouchHelper? = null
    private var disposed = false
    private var penEnabled = creationParams?.get("penEnabled") == true
    private var penStyle = creationParams?.get("style") as? String ?: "PENCIL"
    private var penWidth =
        (creationParams?.get("width") as? Number)?.toFloat()?.coerceAtLeast(0.1f) ?: 3f

    private val rawInputCallback = object : RawInputCallback() {
        override fun onBeginRawDrawing(eraser: Boolean, point: TouchPoint?) =
            beginStroke(point)

        override fun onEndRawDrawing(eraser: Boolean, point: TouchPoint?) =
            sendStroke(false, point)

        override fun onRawDrawingTouchPointMoveReceived(point: TouchPoint?) = Unit

        override fun onRawDrawingTouchPointListReceived(points: TouchPointList?) =
            appendPoints(points)

        override fun onBeginRawErasing(eraser: Boolean, point: TouchPoint?) =
            beginStroke(point)

        override fun onEndRawErasing(eraser: Boolean, point: TouchPoint?) =
            sendStroke(true, point)

        override fun onRawErasingTouchPointMoveReceived(point: TouchPoint?) = Unit

        override fun onRawErasingTouchPointListReceived(points: TouchPointList?) =
            appendPoints(points)
    }

    private fun beginStroke(point: TouchPoint?) {
        synchronized(strokePoints) {
            strokePoints.clear()
            if (point != null) strokePoints.add(point)
        }
    }

    private fun appendPoints(points: TouchPointList?) {
        val values = points?.points ?: return
        synchronized(strokePoints) { strokePoints.addAll(values) }
    }

    /** Hardware eraser shares the point pipeline with strokes; only `isEraser` differs. */
    private fun sendStroke(isEraser: Boolean, point: TouchPoint?) {
        val snapshot = synchronized(strokePoints) {
            if (point != null) strokePoints.add(point)
            strokePoints.map(::pointToMap).also { strokePoints.clear() }
        }
        mainHandler.post {
            if (!disposed) {
                channel.invokeMethod(
                    "stroke",
                    mapOf("isEraser" to isEraser, "points" to snapshot),
                )
            }
        }
    }

    init {
        channel.setMethodCallHandler(this)
        webView.setBackgroundColor(Color.WHITE)
        webView.settings.javaScriptEnabled = creationParams?.get("javaScriptEnabled") == true
        webView.webViewClient = WebViewClient()
        webView.webChromeClient = WebChromeClient()
        if (creationParams?.get("javaScriptEnabled") == true) {
            webView.addJavascriptInterface(WebJsInterface(), "android")
        }
        setContrastOptimize(creationParams?.get("contrastOptimize") == true)
        loadUrl(creationParams?.get("url") as? String ?: "")
        webView.post { if (penEnabled) openPen() }
    }

    /** Page JavaScript can exit writing mode via `android.exitPenMode()`. */
    private inner class WebJsInterface {
        @JavascriptInterface
        fun exitPenMode() {
            mainHandler.post {
                runCatching { touchHelper?.setRawDrawingEnabled(false) }
                channel.invokeMethod("penExitRequested", null)
            }
        }
    }

    override fun getView(): View = webView

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "loadUrl" -> loadUrl(call.argument<String>("url").orEmpty())
                "reload" -> webView.reload()
                "canGoBack" -> {
                    result.success(webView.canGoBack())
                    return
                }
                "goBack" -> if (webView.canGoBack()) webView.goBack()
                "setContrastOptimize" -> setContrastOptimize(
                    call.argument<Boolean>("enabled") == true,
                )
                "setPenEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") == true
                    if (enabled) openPen() else closePen()
                }
                "setPenStyle" -> {
                    penStyle = call.argument<String>("style") ?: penStyle
                    touchHelper?.setStrokeStyle(resolvePenStrokeStyle(penStyle))
                }
                "setPenWidth" -> {
                    penWidth = (call.argument<Number>("width")?.toFloat() ?: penWidth)
                    touchHelper?.setStrokeWidth(penWidth)
                }
                "clearPen" -> {
                    closePen()
                    webView.reload()
                    webView.post { if (penEnabled) openPen() }
                }
                else -> {
                    result.notImplemented()
                    return
                }
            }
            result.success(null)
        } catch (throwable: Throwable) {
            result.error(
                "webview_error",
                throwable.message ?: throwable.javaClass.simpleName,
                throwable.javaClass.name,
            )
        }
    }

    private fun openPen() {
        if (disposed || touchHelper != null || webView.width <= 0) return
        // Disable contrast optimization while writing to avoid interfering with raw input.
        runCatching { EpdController.setWebViewContrastOptimize(webView, false) }
        val limit = Rect()
        webView.getLocalVisibleRect(limit)
        val helper = runCatching {
            TouchHelper.create(webView, rawInputCallback)
                .setStrokeWidth(penWidth)
                .setLimitRect(limit, emptyList())
                .openRawDrawing()
        }.getOrNull() ?: return
        runCatching { helper.setStrokeStyle(resolvePenStrokeStyle(penStyle)) }
        runCatching { helper.setRawDrawingEnabled(true) }
        touchHelper = helper
    }

    private fun closePen() {
        val helper = touchHelper ?: return
        runCatching { helper.setRawDrawingEnabled(false) }
        runCatching { helper.closeRawDrawing() }
        touchHelper = null
    }

    private fun loadUrl(url: String) {
        if (url.isBlank()) {
            webView.loadDataWithBaseURL(
                null,
                "<html><body><h2>BOOX WebView</h2><p>请输入网址后加载。</p></body></html>",
                "text/html",
                "UTF-8",
                null,
            )
        } else {
            webView.loadUrl(url)
        }
    }

    private fun setContrastOptimize(enabled: Boolean) {
        runCatching { EpdController.setWebViewContrastOptimize(webView, enabled) }
    }

    private fun resolvePenStrokeStyle(style: String): Int = when (style) {
        "FOUNTAIN" -> TouchHelper.STROKE_STYLE_FOUNTAIN
        "NEO_BRUSH" -> TouchHelper.STROKE_STYLE_NEO_BRUSH
        "MARKER" -> TouchHelper.STROKE_STYLE_MARKER
        "CHARCOAL" -> TouchHelper.STROKE_STYLE_CHARCOAL
        "CHARCOAL_V2" -> TouchHelper.STROKE_STYLE_CHARCOAL_V2
        "DASH" -> TouchHelper.STROKE_STYLE_DASH
        "SQUARE_PEN" -> TouchHelper.STROKE_STYLE_SQUARE_PEN
        else -> TouchHelper.STROKE_STYLE_PENCIL
    }

    private fun pointToMap(point: TouchPoint): Map<String, Any> = mapOf(
        "x" to point.x,
        "y" to point.y,
        "pressure" to point.pressure,
        "size" to point.size,
        "timestamp" to point.timestamp,
    )

    override fun dispose() {
        disposed = true
        closePen()
        channel.setMethodCallHandler(null)
        webView.stopLoading()
        webView.destroy()
    }
}
