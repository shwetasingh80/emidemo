package com.emi_locker.emi_locker

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log

class LockEnforcerService : Service() {

    companion object {
        private const val TAG = "LockEnforcer"
        private const val CHANNEL_ID = "emi_lock_channel"
        private const val NOTIF_ID = 1001

        fun start(context: Context) {
            context.startForegroundService(Intent(context, LockEnforcerService::class.java))
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, LockEnforcerService::class.java))
        }
    }

    private val handler = Handler(Looper.getMainLooper())

    private val enforceRunnable = object : Runnable {
        override fun run() {
            val locked = getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
                .getBoolean("device_locked", false)

            if (!locked) { stopSelf(); return }

            // Sirf overlay restart karo — bringToFront nahi
            if (android.provider.Settings.canDrawOverlays(this@LockEnforcerService)) {
                EmiOverlayService.start(this@LockEnforcerService)
            } else {
                bringToFront()
            }

            handler.postDelayed(this, 1000)
        }
    }

    private val systemReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_ON,
                Intent.ACTION_USER_PRESENT -> bringToFront()
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(NOTIF_ID, buildNotification())
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        registerReceiver(systemReceiver, filter)
        handler.post(enforceRunnable)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_STICKY

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        try { unregisterReceiver(systemReceiver) } catch (_: Exception) {}
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun bringToFront() {
        try {
            val intent = Intent(this, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
            }
            startActivity(intent)
        } catch (e: Exception) {
            Log.e(TAG, "bringToFront failed: ${e.message}")
            // Fallback: fullscreen notification
            showFullscreenNotification()
        }
    }

    private fun showFullscreenNotification() {
        val fullscreenIntent = Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        val fullscreenPi = PendingIntent.getActivity(
            this, 1, fullscreenIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val notification = Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("EMI Payment Pending")
            .setContentText("Tap karo — EMI bharo device unlock hoga")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setFullScreenIntent(fullscreenPi, true)
            .setContentIntent(fullscreenPi)
            .setOngoing(true)
            .build()
        getSystemService(NotificationManager::class.java)
            .notify(NOTIF_ID + 1, notification)
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID, "EMI Lock Active",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            setShowBadge(false)
            setSound(null, null)
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val pi = PendingIntent.getActivity(
            this, 0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("EMI Payment Pending")
            .setContentText("Device locked - EMI bharo unlock hoga")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentIntent(pi)
            .setOngoing(true)
            .build()
    }
}
