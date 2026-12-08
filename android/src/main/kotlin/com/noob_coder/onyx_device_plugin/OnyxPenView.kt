package com.noob_coder.onyx_device_plugin

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Point
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.graphics.Rect
import android.graphics.RectF
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.view.MotionEvent
import android.view.SurfaceHolder
import android.view.SurfaceView
import android.view.View
import com.onyx.android.sdk.api.data.model.StrokeConfig
import com.onyx.android.sdk.api.device.epd.EpdController
import com.onyx.android.sdk.api.device.epd.UpdateMode
import com.onyx.android.sdk.data.note.TouchPoint
import com.onyx.android.sdk.pen.EpdPenManager
import com.onyx.android.sdk.pen.NeoBrushPenWrapper
import com.onyx.android.sdk.pen.NeoFountainPenWrapper
import com.onyx.android.sdk.pen.NeoMarkerPenWrapper
import com.onyx.android.sdk.pen.RawInputCallback
import com.onyx.android.sdk.pen.TouchHelper
import com.onyx.android.sdk.pen.TouchPointFilterStats
import com.onyx.android.sdk.pen.TouchPointProcessor
import com.onyx.android.sdk.pen.data.PenRect
import com.onyx.android.sdk.pen.data.TouchPointList
import com.onyx.android.sdk.pen.style.StrokeStyle
import com.onyx.android.sdk.utils.BroadcastHelper
import com.onyx.android.sdk.utils.DeviceReceiver
import com.onyx.android.sdk.utils.StringUtils
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.util.Collections
import java.util.concurrent.Executors

internal class OnyxPenViewFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView =
        OnyxPenView(context, messenger, viewId, args as? Map<*, *>)
}

private class OnyxPenView(
    context: Context,
    messenger: BinaryMessenger,
    viewId: Int,
    creationParams: Map<*, *>?,
) : PlatformView, MethodChannel.MethodCallHandler, SurfaceHolder.Callback {
    private val surfaceView = SurfaceView(context)
    private val channel = MethodChannel(messenger, "onyx_device_plugin/pen_view_$viewId")
    private val mainHandler = Handler(Looper.getMainLooper())
    private val strokePoints = Collections.synchronizedList(mutableListOf<TouchPoint>())
    private val manualExecutor = Executors.newSingleThreadExecutor()

    private var touchHelper: TouchHelper? = null
    private var disposed = false

    private var strokeStyle = creationParams.string("style", "PENCIL")
    private var strokeWidth = creationParams.number("strokeWidth", 3f).toFloat()
    private var strokeColor = creationParams.number("strokeColor", Color.BLACK).toInt()
    private var rawRenderEnabled = creationParams.boolean("rawRenderEnabled", true)
    private var inputEnabled = creationParams.boolean("inputEnabled", true)
    private var fingerTouchEnabled = creationParams.boolean("fingerTouchEnabled", false)
    private var penUpRefreshEnabled = creationParams.boolean("penUpRefreshEnabled", false)
    private var penUpRefreshTimeMs = creationParams.number("penUpRefreshTimeMs", 400).toInt()
    // System-wide CTP disabled areas affect the whole app and other pages, so this is off
    // by default; `enableFingerTouch(false)` already blocks finger writing. Users can enable it in settings.
    private var disableFingerTouchWhileWriting =
        creationParams.boolean("disableFingerTouchWhileWriting", false)
    private var autoPauseEnabled = creationParams.boolean("autoPauseEnabled", true)
    private var moveEraserEnabled = creationParams.boolean("moveEraserEnabled", false)
    private var singleRegionMode =
        creationParams?.get("singleRegionMode") as? Boolean
            ?: (creationParams.string("regionMode", "SINGLE") != "MULTI")
    private var managedPen: EpdPenManager? = null
    private var writingRegions = PenRect()

    /**
     * SDK stroke-down/up callbacks are not guaranteed to pair: renderer rebuilds, input
     * pauses, system UI and EPD refreshes can swallow stroke-up. Track state explicitly
     * and use watchdogs to avoid missing stats or a stuck CTP disabled area.
     */
    private var strokeInProgress = false
    private var strokeIsEraser = false

    private var lastPenActiveAt = 0L
    private var lastProgressAt = 0L
    private var overlayMode = false

    /** On a late/missing stroke-up, restore touch first (short timeout), then finish the stroke (long). */
    private val ctpWatchdog = Runnable {
        if (!disposed && strokeInProgress) {
            Log.w(TAG, "ctpWatchdog: reset CTP disable region, end callback pending")
            resetCtpDisableRegion("watchdog")
        }
    }
    private val strokeWatchdog = Runnable {
        if (!disposed && strokeInProgress) {
            Log.w(TAG, "strokeWatchdog: force finish stroke, end callback missing")
            finishStroke(null)
        }
    }

    /**
     * Push Flutter UI to EPD after stroke-up without erasing the SDK writing layer.
     *
     * Tested options (UI / strokes):
     * - `repaintEveryThing(GC)`: UI yes / strokes erased by the full-clear wave.
     * - Canvas redraw: UI yes / strokes become solid lines, losing charcoalV2 texture.
     * - DU partial refresh without unblocking frames: UI no / strokes kept.
     * - `leaveScribbleMode` + GC bands: UI yes / strokes erased.
     *
     * Keep the last structure (frame unblock + UI-only bands) but replace GC with
     * DU / GU / REGAL non-full-clear waves in sequence, covering different GPU paths.
     * Any one can push the UI up without clearing the writing layer. No `repaintEveryThing`
     * and no native redraw, so all 8 pen styles keep their SDK effects.
     */
    private val screenRefresh = Runnable {
        if (!disposed) {
            val result = runCatching {
                val root = surfaceView.rootView
                val metrics = surfaceView.resources.displayMetrics
                val width = root.width.takeIf { it > 0 } ?: metrics.widthPixels
                val height = root.height.takeIf { it > 0 } ?: metrics.heightPixels
                val location = IntArray(2)
                surfaceView.getLocationOnScreen(location)
                val boardTop = location[1]
                val boardBottom = location[1] + surfaceView.height
                EpdController.enableScreenUpdate(root, true)
                // Unblock UI frame submission suppressed by scribble mode. The SDK only
                // calls leaveScribbleMode on the host surfaceView; Flutter frames use
                // FlutterView, so its post must be enabled separately.
                val flutterView = findFlutterView(root)
                EpdController.enablePost(root, 1)
                if (flutterView != null) {
                    EpdController.enablePost(flutterView, 1)
                    // If FlutterView defaults to GC, every UI frame clears the EPD writing
                    // layer, which is why strokes vanish when numbers refresh. Use GU instead.
                    applyFlutterViewUpdateMode(flutterView)
                }
                EpdController.leaveScribbleMode(surfaceView)
                val bands = buildList {
                    if (boardTop > 0) add(intArrayOf(0, 0, width, boardTop))
                    if (boardBottom in 1 until height) {
                        add(intArrayOf(0, boardBottom, width, height))
                    }
                }
                val regal = runCatching { EpdController.supportRegal() }.getOrDefault(false)
                val modes = buildList {
                    add(UpdateMode.DU)
                    add(UpdateMode.GU)
                    if (regal) add(UpdateMode.REGAL)
                }
                // SDMDevice.refreshScreenRegion reflects a hidden View method and may
                // silently fail on DecorView; send it to both root and FlutterView.
                val targets = listOfNotNull(root, flutterView).distinct()
                for (mode in modes) {
                    for (target in targets) {
                        EpdController.postInvalidate(target, mode)
                        for ((left, top, right, bottom) in bands) {
                            EpdController.refreshScreenRegion(
                                target, left, top, right, bottom, mode,
                            )
                        }
                    }
                }
                "modes=$modes targets=${targets.map { it.javaClass.simpleName }} " +
                    "bands=$bands penState=${EpdController.getPenState()}"
            }
            Log.i(
                TAG,
                "screenRefresh(non-GC bands) ok=${result.isSuccess} " +
                    "detail=${result.getOrNull()} " +
                    "error=${result.exceptionOrNull()?.message}",
            )
        }
    }

    private fun scheduleScreenRefresh() {
        mainHandler.removeCallbacks(screenRefresh)
        mainHandler.postDelayed(screenRefresh, SCREEN_REFRESH_DELAY_MS)
    }

    /** Use a non-full-clear partial mode for FlutterView frames to preserve EPD strokes. */
    private fun applyFlutterViewUpdateMode(flutterView: View) {
        runCatching {
            EpdController.setViewDefaultUpdateMode(flutterView, UpdateMode.GU)
        }
    }

    /** Find the FlutterView that hosts Flutter UI, by class name to avoid a compile dependency. */
    private fun findFlutterView(view: View): View? {
        if (view.javaClass.name == "io.flutter.embedding.android.FlutterView") return view
        if (view is android.view.ViewGroup) {
            for (index in 0 until view.childCount) {
                val found = findFlutterView(view.getChildAt(index))
                if (found != null) return found
            }
        }
        return null
    }

    /**
     * Manual pipeline uses the SDK `FEATURE_APP_TOUCH_RENDER` renderer.
     *
     * By default `TouchHelper.create` picks `FEATURE_SF_TOUCH_RENDER` on stylus devices,
     * reading only kernel Wacom events, so injected MotionEvents are ignored. The app
     * renderer takes host View onTouch points and lets `EpdController` draw natively;
     * all 8 pen styles are implemented by the SDK.
     */
    private var manualTouchCapture = false

    private var renderBitmap: Bitmap? = null
    private var renderCanvas: Canvas? = null
    private val renderPaint = Paint().apply {
        isAntiAlias = true
        isDither = true
        style = Paint.Style.STROKE
        color = Color.BLACK
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
        strokeMiter = 4f
    }
    private val erasePaint = Paint().apply {
        isAntiAlias = true
        isDither = true
        style = Paint.Style.STROKE
        color = Color.BLACK
        strokeCap = Paint.Cap.ROUND
        strokeJoin = Paint.Join.ROUND
        strokeMiter = 4f
        strokeWidth = ERASER_STROKE_WIDTH
        xfermode = PorterDuffXfermode(PorterDuff.Mode.CLEAR)
    }

    /** Pause raw input while system UI (notification/status bar) is shown; resume after. */
    private val systemUiReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.action) {
                DeviceReceiver.SYSTEM_UI_DIALOG_OPEN_ACTION,
                DeviceReceiver.SYSTEM_UI_DIALOG_CLOSE_ACTION,
                -> {
                    if (intent.getStringExtra(DeviceReceiver.DIALOG_TYPE) !=
                        DeviceReceiver.DIALOG_TYPE_NOTIFICATION_PANEL
                    ) {
                        return
                    }
                    val open = StringUtils.safelyEquals(
                        intent.action,
                        DeviceReceiver.SYSTEM_UI_DIALOG_OPEN_ACTION,
                    )
                    if (autoPauseEnabled) {
                        // Pausing input breaks the current stroke and stroke-up may never
                        // arrive; reset stroke and CTP state first to avoid a stuck page.
                        if (open) abortStroke("system UI opened")
                        runCatching { touchHelper?.setRawDrawingEnabled(!open) }
                    }
                }
                Intent.ACTION_SCREEN_ON -> {
                    if (autoPauseEnabled && inputEnabled) {
                        runCatching { touchHelper?.setRawDrawingEnabled(true) }
                    }
                }
            }
        }
    }

    private val rawInputCallback = object : RawInputCallback() {
        override fun onBeginRawDrawing(eraser: Boolean, point: TouchPoint?) {
            beginStrokeSession(false, point)
        }

        override fun onEndRawDrawing(eraser: Boolean, point: TouchPoint?) {
            Log.i(TAG, "onEndRawDrawing eraser=$eraser")
            finishStroke(point)
        }

        /**
         * The SDK reports both single moves and full batches (app renderer: single first).
         * Batches already contain every sample; adding singles doubles the count and can
         * close a curve into a D shape. Only renew the watchdog here.
         */
        override fun onRawDrawingTouchPointMoveReceived(point: TouchPoint?) {
            noteStrokeActivity()
        }

        override fun onRawDrawingTouchPointListReceived(points: TouchPointList?) {
            appendPoints(points)
            Log.d(
                TAG,
                "rawPoints count=${points?.points?.size ?: 0} style=$strokeStyle",
            )
            // The SDK EPD layer draws strokes at low latency; only moving erase syncs
            // batches to the offscreen bitmap. Normal strokes are finalized on stroke-up.
            if (moveEraserEnabled) renderPath(points, renderPaint)
        }

        override fun onBeginRawErasing(eraser: Boolean, point: TouchPoint?) {
            beginStrokeSession(true, point)
            if (moveEraserEnabled) {
                runCatching { touchHelper?.setRawDrawingRenderEnabled(false) }
                compositeToSurface()
            }
        }

        override fun onEndRawErasing(eraser: Boolean, point: TouchPoint?) {
            if (moveEraserEnabled) {
                runCatching { touchHelper?.setRawDrawingRenderEnabled(rawRenderEnabled) }
            }
            Log.i(TAG, "onEndRawErasing eraser=$eraser")
            finishStroke(point)
        }

        override fun onRawErasingTouchPointMoveReceived(point: TouchPoint?) {
            noteStrokeActivity()
        }

        override fun onRawErasingTouchPointListReceived(points: TouchPointList?) {
            appendPoints(points)
            if (moveEraserEnabled) renderPath(points, erasePaint)
        }

        /** Report once when the stylus enters sensing range; count even if point is null. */
        override fun onPenActive(point: TouchPoint?) {
            reportPenActive(point)
        }

        /**
         * Stroke-up partial refresh callback. When enabled, the system defers EPD refresh
         * to stroke-up and passes the dirty rect here. The official demo submits the
         * partial refresh itself here; without it strokes never appear. Refresh that rect.
         */
        override fun onPenUpRefresh(refreshRect: RectF?) {
            val rect = refreshRect ?: return
            Log.i(TAG, "onPenUpRefresh rect=$rect")
            runCatching {
                EpdController.refreshScreenRegion(
                    surfaceView,
                    rect.left.toInt(),
                    rect.top.toInt(),
                    rect.right.toInt(),
                    rect.bottom.toInt(),
                    UpdateMode.HAND_WRITING_REPAINT_MODE,
                )
            }
        }
    }

    init {
        channel.setMethodCallHandler(this)
        // Older versions set a full-screen CTP disabled area on stroke-down; it is a
        // system setting that survives reinstall. Always reset it on view creation.
        resetCtpDisableRegion("init")
        // Only setZOrderOnTop makes the native Surface (and SDK EPD strokes) visible,
        // but it covers Flutter content in the same rect, so the example places the
        // toolbar and hints in bottomNavigationBar.
        surfaceView.setZOrderOnTop(true)
        surfaceView.setBackgroundColor(Color.WHITE)
        surfaceView.holder.addCallback(this)
        runCatching {
            BroadcastHelper.ensureRegisterReceiver(
                context,
                systemUiReceiver,
                IntentFilter().apply {
                    addAction(DeviceReceiver.SYSTEM_UI_DIALOG_OPEN_ACTION)
                    addAction(DeviceReceiver.SYSTEM_UI_DIALOG_CLOSE_ACTION)
                    addAction(Intent.ACTION_SCREEN_ON)
                },
            )
        }
    }

    override fun getView(): View = surfaceView

    override fun surfaceCreated(holder: SurfaceHolder) {
        Log.i(TAG, "surfaceCreated size=${surfaceView.width}x${surfaceView.height}")
        openRawDrawing()
        // With setZOrderOnTop the Surface starts black and lockCanvas may fail on
        // creation; post another white clear for the next frame.
        clearSurface()
        surfaceView.post { clearSurface() }
        // The view tree is not stable right after PlatformView insertion; delay changing
        // FlutterView default mode so the first UI frame does not clear EPD strokes.
        mainHandler.postDelayed({
            if (disposed) return@postDelayed
            val root = surfaceView.rootView ?: return@postDelayed
            val flutterView = findFlutterView(root)
            if (flutterView != null) {
                applyFlutterViewUpdateMode(flutterView)
                Log.i(TAG, "flutterView default update mode -> GU")
            } else {
                Log.w(TAG, "flutterView not found on init; will retry on pen up")
            }
        }, 400L)
    }

    private fun installManualTouchListener() {
        surfaceView.setOnTouchListener { _, event -> handleManualTouch(event) }
    }

    override fun surfaceChanged(
        holder: SurfaceHolder,
        format: Int,
        width: Int,
        height: Int,
    ) {
        clearSurface()
    }

    override fun surfaceDestroyed(holder: SurfaceHolder) {
        Log.i(TAG, "surfaceDestroyed")
        closeRawDrawing()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "setInputEnabled" -> {
                    inputEnabled = call.requiredBoolean("enabled")
                    if (!inputEnabled) abortStroke("input disabled")
                    touchHelper?.setRawDrawingEnabled(inputEnabled)
                }
                "setManualTouchCapture" -> {
                    val enabled = call.requiredBoolean("enabled")
                    if (manualTouchCapture != enabled) {
                        // The feature is fixed at TouchHelper.create; rebuilding loses
                        // the current stroke-up callback, so reset stroke and touch state.
                        abortStroke("renderer rebuild")
                        manualTouchCapture = enabled
                        closeRawDrawing()
                        openRawDrawing()
                    }
                    Log.i(TAG, "setManualTouchCapture enabled=$enabled")
                }
                "setOverlayMode" -> {
                    val enabled = call.requiredBoolean("enabled")
                    if (overlayMode != enabled) {
                        overlayMode = enabled
                        // The Surface needs setZOrderOnTop to show but covers Flutter
                        // overlays over the canvas. Lower it below Flutter while an
                        // overlay is open, then restore it.
                        surfaceView.setZOrderOnTop(!enabled)
                        Log.i(TAG, "setOverlayMode enabled=$enabled")
                    }
                }
                "getCtpState" -> {
                    result.success(
                        runCatching {
                            EpdController.isCTPDisableRegion(surfaceView.context)
                        }.getOrDefault(false),
                    )
                    return
                }
                "setRawRenderEnabled" -> {
                    rawRenderEnabled = call.requiredBoolean("enabled")
                    touchHelper?.setRawDrawingRenderEnabled(rawRenderEnabled)
                }
                "setFingerTouchEnabled" -> {
                    fingerTouchEnabled = call.requiredBoolean("enabled")
                    touchHelper?.enableFingerTouch(fingerTouchEnabled)
                    if (fingerTouchEnabled) {
                        applyFingerTouchState(EpdPenManager.PEN_DRAWING)
                    }
                }
                "setFingerTouchState" -> applyFingerTouchState(
                    resolvePenState(call.requiredString("state")),
                )
                "setStyle" -> {
                    strokeStyle = call.requiredString("style")
                    touchHelper?.setStrokeStyle(resolveStrokeStyle(strokeStyle))
                    Log.i(TAG, "setStyle $strokeStyle")
                }
                "setStrokeWidth" -> {
                    strokeWidth = call.requiredNumber("width").toFloat()
                    require(strokeWidth > 0) { "Stroke width must be greater than zero." }
                    touchHelper?.setStrokeWidth(strokeWidth)
                    renderPaint.strokeWidth = strokeWidth
                    Log.i(TAG, "setStrokeWidth $strokeWidth")
                }
                "setColor" -> {
                    strokeColor = call.requiredNumber("color").toInt()
                    touchHelper?.setStrokeColor(strokeColor)
                }
                "setPenUpRefresh" -> {
                    penUpRefreshEnabled = call.requiredBoolean("enabled")
                    penUpRefreshTimeMs = call.requiredNumber("timeMs").toInt()
                    touchHelper?.applyPenUpRefresh(penUpRefreshEnabled)
                    touchHelper?.setPenUpRefreshTimeMs(penUpRefreshTimeMs)
                }
                "setDisableFingerTouchWhileWriting" -> {
                    disableFingerTouchWhileWriting = call.requiredBoolean("enabled")
                    // Turning palm rejection off must clear any leftover disabled area immediately.
                    if (!disableFingerTouchWhileWriting) {
                        abortStroke("anti-mistouch disabled")
                    }
                }
                "setAutoPauseEnabled" -> {
                    autoPauseEnabled = call.requiredBoolean("enabled")
                    if (autoPauseEnabled && inputEnabled) {
                        touchHelper?.setRawDrawingEnabled(true)
                    }
                }
                "setRegionMode" -> {
                    val single = call.requiredString("mode") == "SINGLE"
                    if (singleRegionMode != single) {
                        singleRegionMode = single
                        applyRegionMode()
                    }
                }
                "setMoveEraserEnabled" -> {
                    val enabled = call.requiredBoolean("enabled")
                    if (moveEraserEnabled != enabled) {
                        moveEraserEnabled = enabled
                        // Redraw without recycling the bitmap so toggling keeps finalized strokes.
                        clearSurface()
                    }
                }
                "clear" -> {
                    abortStroke("clear")
                    synchronized(strokePoints) { strokePoints.clear() }
                    recycleRenderBitmap()
                    clearSurface()
                    Log.i(TAG, "clear")
                }
                "getMaxTouchPressure" -> {
                    result.success(EpdController.getMaxTouchPressure())
                    return
                }
                "computeStrokePoints" -> {
                    val points = call.pointList("points").map { it.toTouchPoint() }
                    val width = call.requiredNumber("width").toFloat()
                    val style = call.requiredString("style")
                    result.success(computeStrokePoints(style, points, width))
                    return
                }
                "beginManualStroke" -> beginManualStroke(call)
                "feedManualPoint" -> {
                    val point = call.pointMap("point")
                    manualExecutor.execute {
                        runCatching {
                            EpdController.moveTo(surfaceView, point.x, point.y, strokeWidth)
                            EpdController.addStrokePoint(
                                strokeWidth,
                                point.x,
                                point.y,
                                point.pressure,
                                point.size,
                                point.timestamp.toFloat(),
                            )
                        }
                    }
                }
                "feedManualPoints" -> {
                    val points = call.pointList("points")
                    manualExecutor.execute {
                        points.forEach { point ->
                            runCatching {
                                EpdController.addStrokePoint(
                                    strokeWidth,
                                    point.x,
                                    point.y,
                                    point.pressure,
                                    point.size,
                                    point.timestamp.toFloat(),
                                )
                            }
                        }
                    }
                }
                "finishManualStroke" -> {
                    val point = call.pointMap("point")
                    manualExecutor.execute {
                        runCatching {
                            EpdController.finishStroke(
                                strokeWidth,
                                point.x,
                                point.y,
                                point.pressure,
                                point.size,
                                point.timestamp.toFloat(),
                            )
                            EpdController.penUp()
                        }
                    }
                }
                "filterStrokePoints" -> {
                    result.success(filterStrokePoints(call))
                    return
                }
                "resetStrokeFilterStats" -> TouchPointFilterStats.reset()
                "dumpStrokeFilterStats" -> TouchPointFilterStats.dump()
                "setStrokeRegionConfig" -> setStrokeRegionConfig(call)
                "clearStrokeRegionConfig" ->
                    EpdController.clearScreenHandWritingRegionConfig()
                "setWritingRegions" -> setWritingRegions(call)
                "drawStrokeBitmap" -> {
                    result.success(drawStrokeBitmap(call))
                    return
                }
                "startManagedPenDrawing" -> startManagedPenDrawing(call)
                "feedManagedPenPoint" -> feedManagedPenPoint(call)
                "stopManagedPenDrawing" -> stopManagedPenDrawing()
                "pauseManagedPenDrawing" -> {
                    managedPen?.pauseDrawing()
                        ?: throw IllegalStateException("Managed pen drawing is not started.")
                }
                "resumeManagedPenDrawing" -> {
                    managedPen?.resumeDrawing()
                        ?: throw IllegalStateException("Managed pen drawing is not started.")
                }
                "appendManagedCurvePoint" -> appendManagedCurvePoint(call)
                "getPenState" -> {
                    result.success(penState())
                    return
                }
                "configurePen" -> configurePen(call)
                "setExcludeRects" -> setExcludeRects(call)
                "restartPenDrawing" -> touchHelper?.restartRawDrawing()
                "resetPenDefaults" -> touchHelper?.resetPenDefaultRawDrawing()
                "forceSetPenEnabled" ->
                    touchHelper?.forceSetRawDrawingEnabled(call.requiredBoolean("enabled"))
                "mapPoints" -> {
                    result.success(mapPoints(call))
                    return
                }
                else -> {
                    result.notImplemented()
                    return
                }
            }
            result.success(null)
            // Button taps change Flutter stats/settings text, so refresh it too.
            scheduleScreenRefresh()
        } catch (throwable: Throwable) {
            Log.e(TAG, "onMethodCall ${call.method} failed", throwable)
            // A reply may already be sent; rethrowing becomes an uncaught DartMessenger
            // exception and pollutes the binary messenger queue.
            runCatching {
                result.error(
                    "pen_error",
                    throwable.message ?: throwable.javaClass.simpleName,
                    throwable.javaClass.name,
                )
            }
        }
    }

    private fun applyFingerTouchState(state: Int) {
        runCatching { EpdController.setScreenHandWritingPenState(surfaceView, state) }
    }

    private fun resolvePenState(name: String): Int = when (name) {
        "PEN_START" -> EpdPenManager.PEN_START
        "PEN_DRAWING" -> EpdPenManager.PEN_DRAWING
        "PEN_STOP" -> EpdPenManager.PEN_STOP
        else -> EpdPenManager.PEN_PAUSE
    }

    private fun applyRegionMode() {
        // Toggling raw input off/on breaks the stroke and stroke-up may never arrive.
        abortStroke("region mode change")
        val helper = touchHelper ?: return
        runCatching {
            helper.setRawDrawingEnabled(false)
            if (singleRegionMode) helper.setSingleRegionMode() else helper.setMultiRegionMode()
            helper.setRawDrawingEnabled(inputEnabled)
        }
    }

    /**
     * Forward all touch events to the SDK [TouchHelper]. The app renderer takes points
     * from MotionEvents, `EpdController` draws with the current pen style and reports
     * strokes via RawInputCallback; Flutter does not draw any strokes.
     */
    private fun handleManualTouch(event: MotionEvent): Boolean {
        if (!disposed) {
            runCatching { touchHelper?.onTouchEvent(event) }
        }
        return true
    }

    private fun beginManualStroke(call: MethodCall) {
        val style = call.argument<String>("style") ?: strokeStyle
        val width = call.argument<Number>("width")?.toFloat() ?: strokeWidth
        strokeStyle = style
        strokeWidth = width
        runCatching {
            EpdController.setScreenHandWritingPenState(surfaceView, EpdPenManager.PEN_START)
            EpdController.setStrokeStyle(resolveEpdStrokeStyle(style))
            EpdController.setStrokeWidth(width)
        }
    }

    private fun computeStrokePoints(
        style: String,
        points: List<TouchPoint>,
        width: Float,
    ): List<Map<String, Any>> {
        if (points.isEmpty()) return emptyList()
        val maxPressure = EpdController.getMaxTouchPressure()
        // NeoPenUtils only recognizes fountain/neo-brush/marker types and returns empty
        // lists for others. Use per-style wrappers; styles without a point API pass through.
        val computed = when (style) {
            "FOUNTAIN" -> NeoFountainPenWrapper.computeStrokePoints(points, width, maxPressure)
            "MARKER" -> NeoMarkerPenWrapper.computeStrokePoints(points, width, maxPressure)
            "NEO_BRUSH" -> NeoBrushPenWrapper.computeStrokePoints(points, width, maxPressure)
            else -> null
        }
        return (if (computed.isNullOrEmpty()) points else computed).map(::pointToMap)
    }

    /** Simplify or downsample stroke points with 1.5.9 TouchPointProcessor. */
    private fun filterStrokePoints(call: MethodCall): Map<String, Any> {
        val input = ArrayList(call.pointList("points").map { it.toTouchPoint() })
        val originalCount = input.size
        val tolerance = call.argument<Number>("tolerance")?.toFloat()
        val uniform = call.argument<String>("algorithm") == "UNIFORM"
        val filtered = if (uniform) {
            if (tolerance != null) {
                TouchPointProcessor.filterStrokeWithUniformDownsampling(
                    input,
                    tolerance,
                )
            } else {
                TouchPointProcessor.filterStrokeWithUniformDownsampling(input)
            }
        } else {
            if (tolerance != null) {
                TouchPointProcessor.filterStrokeWithRdp(input, tolerance)
            } else {
                TouchPointProcessor.filterStrokeWithRdp(input)
            }
        }
        return mapOf(
            "points" to filtered.map(::pointToMap),
            "originalCount" to originalCount,
            "filteredCount" to filtered.size,
        )
    }

    /** 1.3.7 screen writing area config: one region plus per-segment pen styles. */
    private fun setStrokeRegionConfig(call: MethodCall) {
        val configs = call.argument<List<*>>("configs").orEmpty().map { raw ->
            @Suppress("UNCHECKED_CAST")
            val entry = raw as? Map<String, Any?> ?: emptyMap()
            StrokeConfig().apply {
                strokeStyle = (entry["strokeStyle"] as? Number)?.toInt() ?: 0
                strokeWidth = (entry["strokeWidth"] as? Number)?.toFloat() ?: 3f
                strokeColor = (entry["strokeColor"] as? Number)?.toInt() ?: Color.BLACK
                eraserRawDrawingEnabled = entry["eraserEnabled"] == true
                eraserRawDrawingPainter = (entry["eraserPainter"] as? Number)?.toInt() ?: 0
                penButton = entry["penButton"] as? String ?: ""
                val values = (entry["params"] as? List<*>)
                    ?.mapNotNull { (it as? Number)?.toFloat() }
                    ?.toFloatArray()
                if (values != null) params = values
            }
        }
        EpdController.setScreenHandWritingRegionConfig(
            call.rect("rect"),
            configs.toTypedArray(),
        )
    }

    /** 1.5.9 PenRect: multiple writing/exclusion areas with an optional 3x3 transform. */
    private fun setWritingRegions(call: MethodCall) {
        val regions = PenRect().apply {
            limitRectList = call.rectList("limitRects")
            excludeRectList = call.rectList("excludeRects")
        }
        val matrix = call.argument<List<*>>("matrix")
            ?.mapNotNull { (it as? Number)?.toFloat() }
        if (matrix != null && matrix.size == 9) {
            regions.applyMatrix(Matrix().apply { setValues(matrix.toFloatArray()) })
        }
        writingRegions = regions
        val limits = regions.limitRectList.ifEmpty { listOf(surfaceRect()) }
        touchHelper?.setLimitRect(limits, regions.excludeRectList)
    }

    /** 1.3.7 bitmap drawing: paint image bytes to the screen writing layer. */
    private fun drawStrokeBitmap(call: MethodCall): Boolean {
        val bytes = call.argument<ByteArray>("bitmap")
            ?: throw IllegalArgumentException("Missing argument: bitmap")
        val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
            ?: throw IllegalArgumentException("Cannot decode bitmap")
        try {
            val point = Point(
                call.argument<Number>("x")?.toInt() ?: 0,
                call.argument<Number>("y")?.toInt() ?: 0,
            )
            return EpdController.drawScreenHandWritingBitmap(bitmap, point)
        } finally {
            bitmap.recycle()
        }
    }

    /** 1.5.9 EpdPenManager pipeline, mutually exclusive with TouchHelper raw drawing. */
    private fun startManagedPenDrawing(call: MethodCall) {
        stopManagedPenDrawing()
        val style = call.argument<String>("style") ?: strokeStyle
        val mode = call.argument<String>("updateMode")
            ?.let { runCatching { UpdateMode.valueOf(it) }.getOrNull() }
        val manager = EpdPenManager().setHostView(surfaceView)
        manager.setStrokeStyle(resolveEpdStrokeStyle(style))
        EpdPenManager.setStrokeColor(strokeColor)
        if (mode != null) manager.setUpdateMode(mode)
        manager.startDrawing()
        managedPen = manager
    }

    private fun feedManagedPenPoint(call: MethodCall) {
        val manager = managedPen
            ?: throw IllegalStateException("Managed pen drawing is not started.")
        val x = call.argument<Number>("x")?.toFloat()
            ?: throw IllegalArgumentException("Missing argument: x")
        val y = call.argument<Number>("y")?.toFloat()
            ?: throw IllegalArgumentException("Missing argument: y")
        when (call.argument<String>("phase")) {
            "DOWN" -> manager.onTouchDown(x, y)
            "UP" -> manager.onTouchUp(x, y)
            else -> manager.onTouchMove(x, y)
        }
    }

    private fun stopManagedPenDrawing() {
        managedPen?.let {
            runCatching { it.penUp() }
            runCatching { it.quitDrawing() }
        }
        managedPen = null
    }

    private fun appendManagedCurvePoint(call: MethodCall) {
        val manager = managedPen
            ?: throw IllegalStateException("Managed pen drawing is not started.")
        val x = call.argument<Number>("x")?.toFloat()
            ?: throw IllegalArgumentException("Missing argument: x")
        val y = call.argument<Number>("y")?.toFloat()
            ?: throw IllegalArgumentException("Missing argument: y")
        val mode = call.argument<String>("mode")?.let {
            runCatching { UpdateMode.valueOf(it) }.getOrNull()
        } ?: UpdateMode.DU
        manager.quadTo(x, y, mode)
    }

    private fun surfaceRect(): Rect = Rect(0, 0, surfaceView.width, surfaceView.height)

    private fun penState(): Map<String, Any> {
        val helper = touchHelper
        return mapOf(
            "created" to (helper?.isRawDrawingCreated() ?: false),
            "inputEnabled" to (helper?.isRawDrawingInputEnabled() ?: false),
            "renderEnabled" to (helper?.isRawDrawingRenderEnabled() ?: false),
        )
    }

    private fun configurePen(call: MethodCall) {
        val helper = touchHelper ?: return
        @Suppress("UNCHECKED_CAST")
        val options = call.argument<Map<String, Any?>>("options") ?: return
        fun bool(key: String) = options[key] as? Boolean
        bool("brushRawDrawingEnabled")?.let { helper.setBrushRawDrawingEnabled(it) }
        bool("eraserRawDrawingEnabled")?.let {
            val painter = (options["eraserPainter"] as? Number)?.toInt() ?: 0
            helper.setEraserRawDrawingEnabled(it, painter)
        }
        bool("sideBtnErase")?.let { helper.enableSideBtnErase(it) }
        bool("filterRepeatMovePoint")?.let { helper.setFilterRepeatMovePoint(it) }
        bool("postInputEvent")?.let { helper.setPostInputEvent(it) }
        bool("touchListenerEnabled")?.let { helper.setTouchListenerEnabled(it) }
        bool("hostViewScrollListenerEnabled")?.let {
            helper.setHostViewScrollListenerEnabled(it)
        }
        bool("penDebugEnabled")?.let { helper.debugLog(it) }
        bool("rawInputReaderEnabled")?.let { helper.setRawInputReaderEnable(it) }
        bool("fingerTouchPressureEnabled")?.let { helper.enableFingerTouchPressure(it) }
        (options["fingerTouchPressure"] as? Number)?.let {
            helper.setFingerTouchPressure(it.toFloat())
        }
        bool("onlyFingerTouch")?.let { helper.onlyEnableFingerTouch(it) }
    }

    private fun setExcludeRects(call: MethodCall) {
        touchHelper?.setExcludeRect(call.rectList("rects"))
    }

    /** Map [x1,y1,x2,y2,...] between View / EPD / raw touch coordinate spaces. */
    private fun mapPoints(call: MethodCall): Map<String, Any> {
        val input = call.argument<List<*>>("points")
            ?.mapNotNull { (it as? Number)?.toFloat() }
            ?.toFloatArray()
            ?: throw IllegalArgumentException("Missing argument: points")
        val output = input.copyOf()
        when (call.argument<String>("mapping")) {
            "TO_EPD" -> EpdController.mapToEpd(surfaceView, input, output)
            "TO_RAW_TOUCH" -> EpdController.mapToRawTouchPoint(surfaceView, input, output)
            else -> EpdController.mapToView(surfaceView, input, output)
        }
        return mapOf("points" to output.map { it.toDouble() })
    }

    private fun openRawDrawing() {
        if (disposed || touchHelper != null || surfaceView.width <= 0 || surfaceView.height <= 0) return
        val limit = Rect()
        surfaceView.getLocalVisibleRect(limit)
        // Configured regions survive Surface recreation; otherwise fall back to the visible area.
        val limits = writingRegions.limitRectList.ifEmpty { listOf(limit) }
        // Default create() picks FEATURE_SF_TOUCH_RENDER on stylus devices (kernel Wacom
        // only); the manual pipeline uses FEATURE_APP_TOUCH_RENDER so the SDK takes host
        // View MotionEvents and EpdController still draws natively.
        val helper = if (manualTouchCapture) {
            TouchHelper.create(
                surfaceView,
                TouchHelper.FEATURE_APP_TOUCH_RENDER,
                rawInputCallback,
            )
        } else {
            TouchHelper.create(surfaceView, rawInputCallback)
        }
        helper.setStrokeWidth(strokeWidth)
            .setLimitRect(limits, writingRegions.excludeRectList)
            .openRawDrawing()
        helper.setStrokeStyle(resolveStrokeStyle(strokeStyle))
        helper.setStrokeColor(strokeColor)
        helper.setRawDrawingRenderEnabled(rawRenderEnabled)
        // The app renderer must accept non-hardware pen sources for injected stylus traces.
        helper.enableFingerTouch(fingerTouchEnabled || manualTouchCapture)
        helper.applyPenUpRefresh(penUpRefreshEnabled)
        helper.setPenUpRefreshTimeMs(penUpRefreshTimeMs)
        if (!singleRegionMode) runCatching { helper.setMultiRegionMode() }
        helper.setRawDrawingEnabled(inputEnabled)
        touchHelper = helper
        // SDK installs its own OnTouchListener in create; replace it with the shared forwarder.
        if (manualTouchCapture) installManualTouchListener()
        renderPaint.strokeWidth = strokeWidth
        // Ensure screen updates are enabled for this view; otherwise strokes never appear.
        val screenUpdate = runCatching {
            EpdController.enableScreenUpdate(surfaceView, true)
        }.getOrDefault(false)
        val defaultMode = runCatching {
            EpdController.getViewDefaultUpdateMode(surfaceView)
        }.getOrNull()
        Log.i(
            TAG,
            "openRawDrawing ok limit=$limit screenUpdate=$screenUpdate " +
                "defaultUpdateMode=$defaultMode penUpRefresh=$penUpRefreshEnabled " +
                "renderFeature=${if (manualTouchCapture) "APP" else "SF"}",
        )
        // SDK or older versions may leave a CTP disabled area on open; reset it once.
        resetCtpDisableRegion("raw drawing opened")
    }

    private fun closeRawDrawing() {
        abortStroke("raw drawing closed")
        val helper = touchHelper ?: return
        runCatching { helper.setRawDrawingEnabled(false) }
        runCatching { helper.closeRawDrawing() }
        touchHelper = null
        Log.i(TAG, "closeRawDrawing")
    }

    /**
     * Only reset system CTP disabled areas; never set one here.
     *
     * `setAppCTPDisableRegion` is global: large areas from older code covered the app bar
     * and dialogs, and a lost stroke-up could leave every page unclickable. The SDK
     * `enableFingerTouch(false)` already blocks finger writing, and Flutter handles palm
     * rejection with AbsorbPointer, so native code no longer touches system CTP settings.
     */
    private fun resetCtpDisableRegion(reason: String) {
        val before = runCatching {
            EpdController.isCTPDisableRegion(surfaceView.context)
        }.getOrDefault(false)
        val appOk = runCatching {
            EpdController.appResetCTPDisableRegion(surfaceView.context)
        }.isSuccess
        val systemOk = if (before) {
            runCatching {
                EpdController.systemResetCTPDisableRegion(surfaceView.context)
            }.isSuccess
        } else {
            null
        }
        val after = runCatching {
            EpdController.isCTPDisableRegion(surfaceView.context)
        }.getOrDefault(false)
        Log.i(
            TAG,
            "resetCtp($reason): before=$before after=$after " +
                "app=$appOk system=$systemOk",
        )
    }

    private fun scheduleStrokeWatchdog() {
        mainHandler.removeCallbacks(ctpWatchdog)
        mainHandler.removeCallbacks(strokeWatchdog)
        mainHandler.postDelayed(ctpWatchdog, CTP_RESET_DELAY_MS)
        mainHandler.postDelayed(strokeWatchdog, STROKE_FINISH_TIMEOUT_MS)
    }

    private fun cancelStrokeWatchdog() {
        mainHandler.removeCallbacks(ctpWatchdog)
        mainHandler.removeCallbacks(strokeWatchdog)
    }

    private fun noteStrokeActivity() {
        if (strokeInProgress) scheduleStrokeWatchdog()
    }

    private fun beginStrokeSession(isEraser: Boolean, point: TouchPoint?) {
        // Drop a previous stroke whose stroke-up was lost so its points do not leak in.
        abortStroke("new stroke begins before previous one ended")
        strokeInProgress = true
        strokeIsEraser = isEraser
        beginStroke(point)
        // Real styluses often skip onPenActive (or pass a null point), so report once on
        // stroke-down; throttling avoids a channel flood while hovering.
        reportPenActive(point)
        Log.i(TAG, "beginStroke style=$strokeStyle width=$strokeWidth eraser=$isEraser")
        scheduleStrokeWatchdog()
        sendPenEvent("started", 0)
    }

    /** Normal stroke-up or watchdog fallback: always reset touch and finalize the stroke. */
    private fun finishStroke(point: TouchPoint?) {
        cancelStrokeWatchdog()
        strokeInProgress = false
        resetCtpDisableRegion("stroke finished")
        endStroke(strokeIsEraser, point)
        sendPenEvent("finished", 0)
        // Let Dart rebuild stats before restoring window updates and doing a full EPD refresh.
        scheduleScreenRefresh()
    }

    /** Renderer rebuild / input pause / clear / dispose: drop the open stroke and reset touch. */
    private fun abortStroke(reason: String) {
        cancelStrokeWatchdog()
        val hadStroke = strokeInProgress
        strokeInProgress = false
        resetCtpDisableRegion(reason)
        if (hadStroke) {
            Log.w(TAG, "abortStroke: $reason")
            synchronized(strokePoints) { strokePoints.clear() }
            sendPenEvent("finished", 0)
        }
    }

    /** One event carries stroke-down/up and live point counts for Dart stats and palm rejection. */
    private fun sendPenEvent(type: String, points: Int) {
        mainHandler.post {
            if (!disposed) {
                invokeDart("penEvent", mapOf("type" to type, "points" to points))
            }
        }
    }

    /** Throttled live point counts so stats update before stroke-up. */
    private fun reportStrokeProgress(count: Int) {
        if (!strokeInProgress) return
        val now = SystemClock.elapsedRealtime()
        if (now - lastProgressAt < STROKE_PROGRESS_INTERVAL_MS) return
        lastProgressAt = now
        sendPenEvent("progress", count)
    }

    private fun reportPenActive(point: TouchPoint?) {
        val now = SystemClock.elapsedRealtime()
        if (now - lastPenActiveAt < PEN_ACTIVE_MIN_INTERVAL_MS) return
        lastPenActiveAt = now
        val value = point ?: TouchPoint(0f, 0f, 0f, 0f, System.currentTimeMillis())
        Log.d(TAG, "penActive x=${value.x} y=${value.y}")
        val payload = pointToMap(value)
        mainHandler.post {
            if (!disposed) invokeDart("penActive", payload)
        }
    }

    /** Native-to-Dart reports use a Result so Dart parse failures show up in logcat. */
    private fun invokeDart(method: String, arguments: Any?) {
        channel.invokeMethod(
            method,
            arguments,
            object : MethodChannel.Result {
                override fun success(result: Any?) = Unit

                override fun error(
                    errorCode: String,
                    errorMessage: String?,
                    errorDetails: Any?,
                ) {
                    Log.w(TAG, "$method delivery failed: $errorCode $errorMessage")
                }

                override fun notImplemented() {
                    Log.w(TAG, "$method not handled by Dart")
                }
            },
        )
    }

    private fun beginStroke(point: TouchPoint?) {
        synchronized(strokePoints) {
            strokePoints.clear()
            if (point != null) strokePoints.add(point)
        }
    }

    private fun appendPoints(points: TouchPointList?) {
        val values = points?.points ?: return
        val count = synchronized(strokePoints) {
            strokePoints.addAll(values)
            strokePoints.size
        }
        noteStrokeActivity()
        reportStrokeProgress(count)
    }

    private fun endStroke(isEraser: Boolean, point: TouchPoint?) {
        val finished: List<TouchPoint> = synchronized(strokePoints) {
            val last = strokePoints.lastOrNull()
            // Some firmware reports (0,0) or the stroke origin on stroke-up. Appending it
            // unconditionally draws a long line back and closes a curve into a D. Accept it
            // only when continuous with the last point.
            if (point != null && last != null) {
                val dx = point.x - last.x
                val dy = point.y - last.y
                if (dx * dx + dy * dy <= MAX_END_POINT_GAP * MAX_END_POINT_GAP) {
                    strokePoints.add(point)
                }
            }
            strokePoints.toList().also { strokePoints.clear() }
        }
        // Strokes are always drawn by the SDK EPD layer; native redraw would lose
        // charcoalV2 grain and turn strokes into solid lines.
        val snapshot = finished.map(::pointToMap)
        Log.i(
            TAG,
            "stroke points=${snapshot.size} eraser=$isEraser style=$strokeStyle",
        )
        mainHandler.post {
            if (!disposed) {
                invokeDart(
                    "stroke",
                    mapOf("isEraser" to isEraser, "points" to snapshot),
                )
            }
        }
    }

    private fun ensureRenderBitmap(): Canvas {
        val existing = renderCanvas
        if (existing != null) return existing
        val bitmap = Bitmap.createBitmap(
            surfaceView.width.coerceAtLeast(1),
            surfaceView.height.coerceAtLeast(1),
            Bitmap.Config.ARGB_8888,
        )
        bitmap.eraseColor(Color.TRANSPARENT)
        renderBitmap = bitmap
        val canvas = Canvas(bitmap)
        renderCanvas = canvas
        return canvas
    }

    private fun renderPath(points: TouchPointList?, paint: Paint) {
        val values = points?.points ?: return
        if (values.isEmpty()) return
        drawPointsToBitmap(values, paint)
        compositeToSurface()
    }

    /** For moving erase only: draw a batch to the offscreen bitmap, not normal strokes. */
    private fun drawPointsToBitmap(points: List<TouchPoint>, paint: Paint) {
        if (points.isEmpty()) return
        val canvas = ensureRenderBitmap()
        val path = Path()
        var previous = points[0]
        path.moveTo(previous.x, previous.y)
        for (index in 1 until points.size) {
            val current = points[index]
            val dx = current.x - previous.x
            val dy = current.y - previous.y
            if (dx * dx + dy * dy > MAX_SEGMENT_LENGTH * MAX_SEGMENT_LENGTH) {
                // Sampling gap or bad point: start a new segment, never close the curve with a long line.
                path.moveTo(current.x, current.y)
            } else {
                path.lineTo(current.x, current.y)
            }
            previous = current
        }
        canvas.drawPath(path, paint)
    }

    /** Composite the offscreen bitmap onto the Surface for moving erase and manual strokes. */
    private fun compositeToSurface() {
        val holder = surfaceView.holder ?: return
        val bitmap = renderBitmap ?: return
        var canvas: Canvas? = null
        try {
            canvas = holder.lockCanvas() ?: return
            // As in the official demo, enable post before committing so the EPD completes the refresh.
            runCatching { EpdController.enablePost(surfaceView, 1) }
            canvas.drawColor(Color.WHITE)
            canvas.drawBitmap(bitmap, 0f, 0f, null)
        } finally {
            if (canvas != null) holder.unlockCanvasAndPost(canvas)
        }
    }

    private fun recycleRenderBitmap() {
        renderCanvas = null
        renderBitmap?.recycle()
        renderBitmap = null
    }

    private fun clearSurface() {
        val holder = surfaceView.holder
        var canvas: Canvas? = null
        try {
            canvas = holder.lockCanvas()
            canvas?.drawColor(Color.WHITE)
            // With moving erase, restore the offscreen bitmap when redrawing the white background.
            renderBitmap?.let { bitmap -> canvas?.drawBitmap(bitmap, 0f, 0f, null) }
        } finally {
            if (canvas != null) holder.unlockCanvasAndPost(canvas)
        }
    }

    private fun resolveStrokeStyle(style: String): Int = when (style) {
        "FOUNTAIN" -> TouchHelper.STROKE_STYLE_FOUNTAIN
        "NEO_BRUSH" -> TouchHelper.STROKE_STYLE_NEO_BRUSH
        "MARKER" -> TouchHelper.STROKE_STYLE_MARKER
        "CHARCOAL" -> TouchHelper.STROKE_STYLE_CHARCOAL
        "CHARCOAL_V2" -> TouchHelper.STROKE_STYLE_CHARCOAL_V2
        "DASH" -> TouchHelper.STROKE_STYLE_DASH
        "SQUARE_PEN" -> TouchHelper.STROKE_STYLE_SQUARE_PEN
        else -> TouchHelper.STROKE_STYLE_PENCIL
    }

    private fun resolveEpdStrokeStyle(style: String): Int = when (style) {
        "FOUNTAIN" -> StrokeStyle.FOUNTAIN
        "NEO_BRUSH" -> StrokeStyle.NEO_BRUSH
        "MARKER" -> StrokeStyle.MARKER
        "CHARCOAL" -> StrokeStyle.CHARCOAL
        "CHARCOAL_V2" -> StrokeStyle.CHARCOAL_V2
        "DASH" -> StrokeStyle.DASH
        "SQUARE_PEN" -> StrokeStyle.SQUARE_PEN
        else -> StrokeStyle.PENCIL
    }

    private fun pointToMap(point: TouchPoint): Map<String, Any> = mapOf(
        "x" to point.x,
        "y" to point.y,
        "pressure" to point.pressure,
        "size" to point.size,
        "timestamp" to point.timestamp,
    )

    override fun dispose() {
        // CTP disabled areas are system-wide; always reset on dispose or other pages lock up.
        abortStroke("dispose")
        disposed = true
        mainHandler.removeCallbacks(screenRefresh)
        // Restore FlutterView default update mode to avoid affecting other pages.
        runCatching {
            surfaceView.rootView?.let { root ->
                findFlutterView(root)?.let { EpdController.resetUpdateMode(it) }
            }
        }
        stopManagedPenDrawing()
        closeRawDrawing()
        recycleRenderBitmap()
        runCatching {
            BroadcastHelper.ensureUnregisterReceiver(surfaceView.context, systemUiReceiver)
        }
        runCatching {
            surfaceView.holder.removeCallback(this)
        }
        manualExecutor.shutdownNow()
        channel.setMethodCallHandler(null)
    }
}

/**
 * onyxsdk-pen 1.5.9 deprecates `TouchHelper.setPenUpRefreshEnabled` but offers no
 * replacement; it still forwards to RawInputManager. Stroke-up partial refresh must be
 * submitted from `RawInputCallback.onPenUpRefresh`, so keep the call and suppress the
 * warning here.
 */
@Suppress("DEPRECATION")
private fun TouchHelper.applyPenUpRefresh(enabled: Boolean) {
    setPenUpRefreshEnabled(enabled)
}

private const val ERASER_STROKE_WIDTH = 20f
private const val TAG = "OnyxPenView"

/** With no new points after stroke-down, restore touch first to avoid a lost-callback lockup. */
private const val CTP_RESET_DELAY_MS = 1200L

/** Finalize the stroke when stroke-up is lost so counts are still reported. */
private const val STROKE_FINISH_TIMEOUT_MS = 4000L

/** Minimum interval for pen-active reports to avoid flooding the channel while hovering. */
private const val PEN_ACTIVE_MIN_INTERVAL_MS = 250L

/** Live point-count report interval; no per-point repaint on E-ink. */
private const val STROKE_PROGRESS_INTERVAL_MS = 250L

/** Leave one frame for Dart to rebuild UI after stroke-up, then run a full EPD refresh. */
private const val SCREEN_REFRESH_DELAY_MS = 150L

/** Max plausible gap (physical px) between stroke-up point and last point; larger is invalid. */
private const val MAX_END_POINT_GAP = 60f

/** Max plausible gap between samples; larger gaps start a new segment to avoid closing lines. */
private const val MAX_SEGMENT_LENGTH = 150f

private fun Map<*, *>?.string(key: String, fallback: String): String =
    this?.get(key) as? String ?: fallback

private fun Map<*, *>?.number(key: String, fallback: Number): Number =
    this?.get(key) as? Number ?: fallback

private fun Map<*, *>?.boolean(key: String, fallback: Boolean): Boolean =
    this?.get(key) as? Boolean ?: fallback

private class ManualPoint(
    val x: Float,
    val y: Float,
    val pressure: Float,
    val size: Float,
    val timestamp: Long,
)

private fun MethodCall.pointMap(name: String): ManualPoint {
    @Suppress("UNCHECKED_CAST")
    val map = argument<Map<String, Any?>>(name)
        ?: throw IllegalArgumentException("Missing argument: $name")
    fun doubleOf(key: String) = (map[key] as? Number)?.toDouble() ?: 0.0
    return ManualPoint(
        doubleOf("x").toFloat(),
        doubleOf("y").toFloat(),
        doubleOf("pressure").toFloat(),
        doubleOf("size").toFloat(),
        (map["timestamp"] as? Number)?.toLong() ?: System.currentTimeMillis(),
    )
}

private fun MethodCall.pointList(name: String): List<ManualPoint> {
    @Suppress("UNCHECKED_CAST")
    val list = argument<List<Map<String, Any?>>>(name) ?: return emptyList()
    return list.map { entry ->
        fun doubleOf(key: String) = (entry[key] as? Number)?.toDouble() ?: 0.0
        ManualPoint(
            doubleOf("x").toFloat(),
            doubleOf("y").toFloat(),
            doubleOf("pressure").toFloat(),
            doubleOf("size").toFloat(),
            (entry["timestamp"] as? Number)?.toLong() ?: System.currentTimeMillis(),
        )
    }
}

private fun ManualPoint.toTouchPoint(): TouchPoint =
    TouchPoint(x, y, pressure, size, timestamp)

private fun MethodCall.rect(name: String): Rect {
    @Suppress("UNCHECKED_CAST")
    val map = argument<Map<String, Any?>>(name)
        ?: throw IllegalArgumentException("Missing argument: $name")
    fun value(key: String) = (map[key] as? Number)?.toInt() ?: 0
    return Rect(value("left"), value("top"), value("right"), value("bottom"))
}

private fun MethodCall.rectList(name: String): MutableList<Rect> {
    @Suppress("UNCHECKED_CAST")
    val list = argument<List<Map<String, Any?>>>(name) ?: return mutableListOf()
    return list.map { entry ->
        fun value(key: String) = (entry[key] as? Number)?.toInt() ?: 0
        Rect(value("left"), value("top"), value("right"), value("bottom"))
    }.toMutableList()
}

private fun MethodCall.requiredString(name: String): String =
    argument<String>(name) ?: throw IllegalArgumentException("Missing argument: $name")

private fun MethodCall.requiredBoolean(name: String): Boolean =
    argument<Boolean>(name) ?: throw IllegalArgumentException("Missing argument: $name")

private fun MethodCall.requiredNumber(name: String): Number =
    argument<Number>(name) ?: throw IllegalArgumentException("Missing argument: $name")
