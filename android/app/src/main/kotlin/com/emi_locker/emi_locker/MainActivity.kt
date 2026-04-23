package com.emi_locker.emi_locker

import android.app.ActivityManager
import android.app.KeyguardManager
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "emi_locker/device"
    private var isLocked = false

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.getBooleanExtra("open_payment", false)) {
            // Flutter ko batao payment screen open karo
            flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                    io.flutter.plugin.common.MethodChannel(messenger, "emi_locker/device")
                        .invokeMethod("openPaymentScreen", null)
                }, 300)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        syncLockState()
        if (isLocked) {
            applyAllRestrictions()
            requestOverlayPermissionIfNeeded()
        }
    }

    override fun onStart() {
        super.onStart()
        syncLockState()
        if (isLocked) applyAllRestrictions()
    }

    override fun onResume() {
        super.onResume()
        syncLockState()
        if (isLocked) {
            applyAllRestrictions()
            // Recent apps se hata do
            val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            am.appTasks?.forEach { it.setExcludeFromRecents(true) }
        }
    }

    // Home button press
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (isLocked) bringToFront()
    }

    // Focus lost - recent apps, notifications, etc.
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus && isLocked) bringToFront()
    }

    // Back button
    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        if (isLocked) return  // Back button completely disable
        super.onBackPressed()
    }

    private fun syncLockState() {
        isLocked = getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
            .getBoolean("device_locked", false)
    }

    private fun applyAllRestrictions() {
        // Layer 1: Window flags
        window.addFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
            WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
            WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_ALLOW_LOCK_WHILE_SCREEN_ON
        )

        // Layer 2: Keyguard dismiss
        val km = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        km.requestDismissKeyguard(this, null)

        // Layer 3: Device Admin - status bar disable
        val dpc = EmiDpcManager(this)
        if (dpc.isDeviceAdminActive()) {
            try {
                val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                val admin = ComponentName(this, EmiDeviceAdminReceiver::class.java)
                dpm.setStatusBarDisabled(admin, true)
            } catch (_: Exception) {}
        }

        // Layer 4: Device Owner - full kiosk
        if (dpc.isDeviceOwner()) {
            try { startLockTask() } catch (_: Exception) {}
        }

        // Layer 5: Overlay - status bar pull-down block
        if (Settings.canDrawOverlays(this)) {
            StatusBarBlocker.block(this)
        }
    }

    private fun removeAllRestrictions() {
        window.clearFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
            WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
            WindowManager.LayoutParams.FLAG_ALLOW_LOCK_WHILE_SCREEN_ON
        )
        try {
            val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
            val admin = ComponentName(this, EmiDeviceAdminReceiver::class.java)
            dpm.setStatusBarDisabled(admin, false)
        } catch (_: Exception) {}
        StatusBarBlocker.unblock(this)
        try { stopLockTask() } catch (_: Exception) {}
    }

    private fun bringToFront() {
        startActivity(
            Intent(this, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_REORDER_TO_FRONT or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
            }
        )
    }

    private fun requestOverlayPermissionIfNeeded() {
        if (!Settings.canDrawOverlays(this)) {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.parse("package:$packageName")
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val service = "$packageName/${EmiAccessibilityService::class.java.canonicalName}"
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false
        return enabledServices.split(":").any { it.equals(service, ignoreCase = true) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                val dpc = EmiDpcManager(this)
                when (call.method) {
                    "hasOverlayPermission" -> {
                        result.success(Settings.canDrawOverlays(this))
                    }

                    "requestOverlayPermission" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(true)
                    }

                    "isDeviceOwner"       -> result.success(dpc.isDeviceOwner())
                    "isDeviceAdminActive" -> result.success(dpc.isDeviceAdminActive())
                    "isLocked"            -> result.success(dpc.isCurrentlyLocked())

                    "lockDevice" -> {
                        val success = dpc.lockDevice()
                        if (success) {
                            isLocked = true
                            applyAllRestrictions()
                            LockEnforcerService.start(this)
                            if (Settings.canDrawOverlays(this)) {
                                EmiOverlayService.start(this)
                            }
                        }
                        result.success(success)
                    }

                    "hideOverlay" -> {
                        EmiOverlayService.stop(this)
                        result.success(true)
                    }

                    "showOverlay" -> {
                        if (Settings.canDrawOverlays(this)) {
                            EmiOverlayService.start(this)
                        }
                        result.success(true)
                    }

                    "unlockDevice" -> {
                        val success = dpc.unlockDevice()
                        if (success) {
                            isLocked = false
                            removeAllRestrictions()
                            LockEnforcerService.stop(this)
                            EmiOverlayService.stop(this)
                        }
                        result.success(success)
                    }

                    "releaseDevice" -> {
                        removeAllRestrictions()
                        LockEnforcerService.stop(this)
                        result.success(dpc.releaseDevice())
                    }

                    "startLockTask" -> {
                        try { startLockTask() } catch (_: Exception) {}
                        result.success(true)
                    }
                    "stopLockTask" -> {
                        try { stopLockTask() } catch (_: Exception) {}
                        result.success(true)
                    }

                    "enableAdmin" -> {
                        startActivity(
                            Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
                                putExtra(
                                    DevicePolicyManager.EXTRA_DEVICE_ADMIN,
                                    ComponentName(this@MainActivity, EmiDeviceAdminReceiver::class.java)
                                )
                            }
                        )
                        result.success(true)
                    }

                    "isAccessibilityEnabled" -> {
                        result.success(isAccessibilityServiceEnabled())
                    }

                    "requestAccessibilityPermission" -> {
                        startActivity(
                            Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
