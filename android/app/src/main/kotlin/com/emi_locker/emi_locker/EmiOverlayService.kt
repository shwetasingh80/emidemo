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
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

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

    private var overlayView: android.view.View? = null
    private lateinit var wm: WindowManager

    private val screenReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_ON,
                Intent.ACTION_USER_PRESENT -> showOverlay()
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
        startForeground(NOTIF_ID, buildNotification())

        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        registerReceiver(screenReceiver, filter)
        showOverlay()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val hide = intent?.getBooleanExtra("hide_overlay", false) ?: false
        if (hide) removeOverlay() else showOverlay()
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
        if (!android.provider.Settings.canDrawOverlays(this)) return

        try {
            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD,
                PixelFormat.OPAQUE
            ).apply {
                gravity = Gravity.TOP or Gravity.START
                screenBrightness = 1.0f
            }

            val view = buildLockView()
            wm.addView(view, params)
            overlayView = view
            Log.d(TAG, "Overlay shown")
        } catch (e: Exception) {
            Log.e(TAG, "showOverlay failed: ${e.message}")
        }
    }

    private fun removeOverlay() {
        try {
            overlayView?.let { wm.removeView(it); overlayView = null }
        } catch (_: Exception) {}
    }

    private fun buildLockView(): android.view.View {
        val prefs = getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
        val dueAmount = prefs.getString("emi_amount", "0") ?: "0"
        val productName = prefs.getString("product_name", "Device") ?: "Device"
        val paidEmis = prefs.getInt("paid_emis", 0)
        val totalEmis = prefs.getInt("total_emis", 0)
        val dueDate = prefs.getString("due_date", "") ?: ""
        val payLink = prefs.getString("payment_link", "") ?: ""
        val phone = prefs.getString("finance_phone", "") ?: ""

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#0D0D14"))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.MATCH_PARENT
            )
            // background touches consume karo but buttons kaam karein
        }

        root.addView(TextView(this).apply {
            text = "🔒"
            textSize = 52f
            gravity = Gravity.CENTER
        })

        root.addView(TextView(this).apply {
            text = "Device Locked"
            textSize = 26f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setTypeface(typeface, Typeface.BOLD)
            setPadding(0, 20, 0, 6)
        })

        root.addView(TextView(this).apply {
            text = "EMI payment pending hai"
            textSize = 13f
            setTextColor(Color.parseColor("#6B7280"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 32)
        })

        // EMI Info Card
        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#1A1A22"))
            setPadding(48, 32, 48, 32)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(48, 0, 48, 0) }
        }

        fun addRow(label: String, value: String, valueColor: String = "#FFFFFF") {
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                layoutParams = LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT
                ).apply { setMargins(0, 8, 0, 8) }
            }
            row.addView(TextView(this).apply {
                text = label
                textSize = 12f
                setTextColor(Color.parseColor("#6B7280"))
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            })
            row.addView(TextView(this).apply {
                text = value
                textSize = 13f
                setTextColor(Color.parseColor(valueColor))
                setTypeface(typeface, Typeface.BOLD)
                gravity = Gravity.END
                layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
            })
            card.addView(row)
        }

        addRow("Device", productName)
        addRow("EMI Progress", "$paidEmis / $totalEmis paid")
        addRow("Due Amount", "₹$dueAmount", "#F59E0B")
        if (dueDate.isNotEmpty()) addRow("Due Date", dueDate, "#EF4444")
        root.addView(card)

        // Pay button
        root.addView(Button(this).apply {
            text = "Pay EMI Now — ₹$dueAmount"
            textSize = 15f
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.parseColor("#EF4444"))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(48, 32, 48, 12) }
            setOnClickListener {
                // Overlay temporarily hide karo
                removeOverlay()
                // Flutter lock screen open karo
                startActivity(Intent(this@EmiOverlayService, MainActivity::class.java).apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT)
                    putExtra("open_payment", true)
                })
            }
        })

        // Call button
        root.addView(Button(this).apply {
            text = "📞 Finance Company se Baat Karo"
            textSize = 13f
            setTextColor(Color.parseColor("#9CA3AF"))
            setBackgroundColor(Color.parseColor("#1A1A22"))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(48, 0, 48, 0) }
            setOnClickListener {
                if (phone.isNotEmpty()) {
                    try {
                        startActivity(Intent(Intent.ACTION_DIAL,
                            android.net.Uri.parse("tel:$phone")).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        })
                    } catch (_: Exception) {}
                }
            }
        })

        return root
    }

    private fun createNotificationChannel() {
        val ch = NotificationChannel(CHANNEL_ID, "EMI Lock",
            NotificationManager.IMPORTANCE_LOW).apply {
            setShowBadge(false); setSound(null, null)
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
    }

    private fun buildNotification(): Notification {
        val pi = PendingIntent.getActivity(this, 0,
            Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("EMI Payment Pending")
            .setContentText("Device locked - EMI bharo unlock hoga")
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentIntent(pi)
            .setOngoing(true)
            .build()
    }
}
