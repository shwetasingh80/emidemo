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
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.IBinder
import android.util.Log
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Ye service ek overlay window banata hai - exactly call screen jaisa
 * Kisi bhi app ke upar aa jaata hai, dismiss nahi hota
 * Sirf admin unlock kare tab hata
 */
class EmiOverlayService : Service() {

    companion object {
        private const val TAG = "EmiOverlay"
        private const val CHANNEL_ID = "emi_overlay_channel"
        private const val NOTIF_ID = 2001

        fun start(context: Context) {
            context.startForegroundService(Intent(context, EmiOverlayService::class.java))
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, EmiOverlayService::class.java))
        }
    }

    private var overlayView: View? = null
    private lateinit var windowManager: WindowManager

    // Screen on hone pe overlay wapas dikhao
    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_ON ||
                intent.action == Intent.ACTION_USER_PRESENT) {
                showOverlay()
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
        startForeground(NOTIF_ID, buildNotification())

        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        registerReceiver(screenReceiver, filter)

        showOverlay()
        Log.d(TAG, "EmiOverlayService started")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        showOverlay()
        return START_STICKY
    }

    override fun onDestroy() {
        removeOverlay()
        try { unregisterReceiver(screenReceiver) } catch (_: Exception) {}
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun showOverlay() {
        if (overlayView != null) return
        if (!android.provider.Settings.canDrawOverlays(this)) {
            Log.e(TAG, "Overlay permission nahi hai")
            return
        }

        try {
            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD,
                PixelFormat.OPAQUE
            ).apply {
                gravity = Gravity.TOP or Gravity.START
                screenBrightness = 1.0f
            }

            val view = buildLockView()
            windowManager.addView(view, params)
            overlayView = view
            Log.d(TAG, "Overlay shown")
        } catch (e: Exception) {
            Log.e(TAG, "showOverlay failed: ${e.message}")
        }
    }

    private fun removeOverlay() {
        try {
            overlayView?.let {
                windowManager.removeView(it)
                overlayView = null
            }
        } catch (_: Exception) {}
    }

    private fun buildLockView(): View {
        // Root layout - puri screen cover karo
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#0D0D14"))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.MATCH_PARENT
            )
        }

        // Lock icon text
        val lockIcon = TextView(this).apply {
            text = "🔒"
            textSize = 48f
            gravity = Gravity.CENTER
        }

        // "Device Locked" title
        val title = TextView(this).apply {
            text = "Device Locked"
            textSize = 24f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setTypeface(typeface, Typeface.BOLD)
            setPadding(0, 24, 0, 8)
        }

        // Subtitle
        val subtitle = TextView(this).apply {
            text = "EMI payment pending hai"
            textSize = 14f
            setTextColor(Color.parseColor("#6B7280"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 48)
        }

        // EMI info card
        val card = buildEmiCard()

        // Pay button
        val payBtn = Button(this).apply {
            text = "Abhi EMI Bharo"
            textSize = 16f
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.parseColor("#EF4444"))
            setPadding(48, 24, 48, 24)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(48, 32, 48, 16) }
            setOnClickListener {
                // Payment app open karo
                try {
                    val prefs = getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
                    val payLink = prefs.getString("payment_link", "") ?: ""
                    if (payLink.isNotEmpty()) {
                        val intent = Intent(Intent.ACTION_VIEW,
                            android.net.Uri.parse(payLink)).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                    }
                } catch (_: Exception) {}
            }
        }

        // Call button
        val callBtn = Button(this).apply {
            text = "📞 Finance Company se Baat Karo"
            textSize = 13f
            setTextColor(Color.parseColor("#9CA3AF"))
            setBackgroundColor(Color.parseColor("#1A1A22"))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(48, 0, 48, 0) }
            setOnClickListener {
                try {
                    val prefs = getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
                    val phone = prefs.getString("finance_phone", "") ?: ""
                    if (phone.isNotEmpty()) {
                        val intent = Intent(Intent.ACTION_DIAL,
                            android.net.Uri.parse("tel:$phone")).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                    }
                } catch (_: Exception) {}
            }
        }

        root.addView(lockIcon)
        root.addView(title)
        root.addView(subtitle)
        root.addView(card)
        root.addView(payBtn)
        root.addView(callBtn)

        return root
    }

    private fun buildEmiCard(): LinearLayout {
        val prefs = getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#1A1A22"))
            setPadding(48, 32, 48, 32)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(48, 0, 48, 0) }
        }

        val dueAmount = prefs.getString("emi_amount", "0") ?: "0"
        val dueDate = prefs.getString("due_date", "") ?: ""
        val productName = prefs.getString("product_name", "Device") ?: "Device"
        val paidEmis = prefs.getInt("paid_emis", 0)
        val totalEmis = prefs.getInt("total_emis", 0)

        fun addRow(label: String, value: String, valueColor: String = "#FFFFFF") {
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                ).apply { setMargins(0, 8, 0, 8) }
            }
            val lbl = TextView(this).apply {
                text = label
                textSize = 12f
                setTextColor(Color.parseColor("#6B7280"))
                layoutParams = LinearLayout.LayoutParams(0,
                    LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            val val_ = TextView(this).apply {
                text = value
                textSize = 13f
                setTextColor(Color.parseColor(valueColor))
                setTypeface(typeface, Typeface.BOLD)
                gravity = Gravity.END
                layoutParams = LinearLayout.LayoutParams(0,
                    LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            }
            row.addView(lbl)
            row.addView(val_)
            card.addView(row)
        }

        addRow("Device", productName)
        addRow("EMI Progress", "$paidEmis / $totalEmis paid")
        addRow("Due Amount", "₹$dueAmount", "#F59E0B")
        if (dueDate.isNotEmpty()) addRow("Due Date", dueDate, "#EF4444")

        return card
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID, "EMI Lock",
            NotificationManager.IMPORTANCE_LOW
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
            .setContentText("Device locked - EMI bharo")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentIntent(pi)
            .setOngoing(true)
            .build()
    }
}
