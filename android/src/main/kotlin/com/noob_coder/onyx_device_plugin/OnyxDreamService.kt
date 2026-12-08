package com.noob_coder.onyx_device_plugin

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.os.Build
import android.service.dreams.DreamService
import android.widget.ImageView
import com.onyx.android.sdk.common.request.WakeLockHolder
import java.util.Random

/**
 * Onyx screen-saver (Daydream) service.
 *
 * Select this service in system Screen saver settings to enable it. It is non-interactive
 * and full-screen, periodically refreshes text at random positions, holds a WakeLock via
 * [WakeLockHolder] during each refresh, and wakes the device with AlarmManager.
 *
 * Hosts that do not need it can remove it in their Manifest:
 * `<service tools:node="remove" android:name="com.noob_coder.onyx_device_plugin.OnyxDreamService" />`
 */
class OnyxDreamService : DreamService() {
    private companion object {
        const val ACTION_REFRESH = "com.noob_coder.onyx_device_plugin.action.REFRESH"
        const val DOZE_DELAY_MILLIS = 1200L
        const val WAKELOCK_DURATION_MILLIS = DOZE_DELAY_MILLIS + 500
        const val REFRESH_INTERVAL_MILLIS = 5000L
        const val TEXT_SIZE = 50f
        const val TEXT = "Hello, Daydream!"
    }

    private var imageView: ImageView? = null
    private var alarmManager: AlarmManager? = null
    private var pendingIntent: PendingIntent? = null
    private var wakeLockHolder: WakeLockHolder? = null
    private var refreshReceiver: BroadcastReceiver? = null
    private val paint = Paint().apply {
        color = Color.BLACK
        textSize = TEXT_SIZE
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        isInteractive = false
        isFullscreen = true
        imageView = ImageView(this).apply { setBackgroundColor(Color.WHITE) }
        setContentView(imageView)
    }

    override fun onDreamingStarted() {
        super.onDreamingStarted()
        alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        pendingIntent = PendingIntent.getBroadcast(
            this,
            0,
            Intent(ACTION_REFRESH),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        registerRefreshBroadcast()
        startBitmapAnimation()
        // Delayed entry into Doze saves screen-saver power.
        imageView?.postDelayed(::startDozing, DOZE_DELAY_MILLIS)
    }

    override fun onDreamingStopped() {
        super.onDreamingStopped()
        imageView?.removeCallbacks(::startDozing)
        pendingIntent?.let { alarmManager?.cancel(it) }
        unregisterRefreshBroadcast()
        stopDozing()
        wakeLockHolder?.releaseWakeLock()
        wakeLockHolder = null
    }

    override fun onDetachedFromWindow() {
        imageView = null
        super.onDetachedFromWindow()
    }

    private fun startBitmapAnimation() {
        try {
            // Hold a WakeLock so the device stays awake between refreshes.
            val holder = WakeLockHolder()
            wakeLockHolder = holder
            holder.acquireWakeLock(
                this,
                WakeLockHolder.FULL_FLAGS,
                javaClass.simpleName,
                WAKELOCK_DURATION_MILLIS.toInt(),
            )
            showNextBitmap()
            scheduleNextRefresh()
        } finally {
            wakeLockHolder?.releaseWakeLock()
        }
    }

    private fun scheduleNextRefresh() {
        val intent = pendingIntent ?: return
        // The official demo mistakenly uses an absolute time here and fires immediately; use an offset from now.
        alarmManager?.setExact(
            AlarmManager.RTC_WAKEUP,
            System.currentTimeMillis() + REFRESH_INTERVAL_MILLIS,
            intent,
        )
    }

    private fun showNextBitmap() {
        val view = imageView ?: return
        val width = view.width.takeIf { it > 0 } ?: resources.displayMetrics.widthPixels
        val height = view.height.takeIf { it > 0 } ?: resources.displayMetrics.heightPixels
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        bitmap.eraseColor(Color.WHITE)

        val textWidth = paint.measureText(TEXT)
        val random = Random()
        val x = random.nextInt((width - textWidth).coerceAtLeast(1f).toInt()).toFloat()
        val y = random.nextInt((height - TEXT_SIZE).coerceAtLeast(1f).toInt()).toFloat()

        Canvas(bitmap).drawText(TEXT, x, y, paint)
        view.setImageBitmap(bitmap)
    }

    private fun registerRefreshBroadcast() {
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action == ACTION_REFRESH) {
                    showNextBitmap()
                    scheduleNextRefresh()
                }
            }
        }
        refreshReceiver = receiver
        runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(
                    receiver,
                    IntentFilter(ACTION_REFRESH),
                    Context.RECEIVER_NOT_EXPORTED,
                )
            } else {
                registerReceiver(receiver, IntentFilter(ACTION_REFRESH))
            }
        }
    }

    private fun unregisterRefreshBroadcast() {
        refreshReceiver?.let { receiver ->
            runCatching { unregisterReceiver(receiver) }
        }
        refreshReceiver = null
    }

    private fun startDozing() {
        runCatching {
            DreamService::class.java.getDeclaredMethod("startDozing").apply {
                isAccessible = true
            }.invoke(this)
        }
    }

    private fun stopDozing() {
        runCatching {
            DreamService::class.java.getDeclaredMethod("stopDozing").apply {
                isAccessible = true
            }.invoke(this)
        }
    }
}
