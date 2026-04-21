package com.emi_locker.emi_locker

import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.util.Log

class EmiDpcManager(private val context: Context) {

    companion object {
        private const val TAG = "EmiDpcManager"
        private const val PREFS = "emi_dpc"
        private const val KEY_LOCKED = "device_locked"

        // Ye apps kabhi band nahi honge - calls + EMI app
        private val ESSENTIAL_APPS = setOf(
            "com.android.phone",
            "com.android.dialer",
            "com.google.android.dialer",
            "com.samsung.android.dialer",
            "com.android.incallui",
        )
    }

    private val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
    private val adminComponent = ComponentName(context, EmiDeviceAdminReceiver::class.java)
    private val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun isDeviceAdminActive(): Boolean = dpm.isAdminActive(adminComponent)

    fun isDeviceOwner(): Boolean = dpm.isDeviceOwnerApp(context.packageName)

    fun isCurrentlyLocked(): Boolean = prefs.getBoolean(KEY_LOCKED, false)

    // ── LOCK - Admin jab EMI nahi aati tab call karta hai ──────────────────
    fun lockDevice(): Boolean {
        return try {
            if (!isDeviceAdminActive()) {
                Log.e(TAG, "Device admin not active - lock nahi ho sakta")
                return false
            }

            if (isDeviceOwner()) {
                // Full kiosk mode - Device Owner hai
                dpm.setLockTaskPackages(adminComponent, arrayOf(context.packageName))
                dpm.setStatusBarDisabled(adminComponent, true)
                dpm.setCameraDisabled(adminComponent, true)
                suspendAllApps(suspend = true)
            }

            // Device Admin se bhi screen lock hoti hai - Device Owner ki zaroorat nahi
            dpm.lockNow()

            prefs.edit().putBoolean(KEY_LOCKED, true).apply()
            Log.d(TAG, "Device LOCKED")
            true
        } catch (e: Exception) {
            Log.e(TAG, "Lock failed: ${e.message}")
            false
        }
    }

    // ── UNLOCK - Admin jab EMI aa jaaye tab call karta hai ─────────────────
    fun unlockDevice(): Boolean {
        return try {
            // 1. Sab apps wapas chalu karo
            suspendAllApps(suspend = false)

            // 2. Lock task hatao
            if (isDeviceOwner()) {
                dpm.setLockTaskPackages(adminComponent, arrayOf())
                dpm.setStatusBarDisabled(adminComponent, false)
                dpm.setCameraDisabled(adminComponent, false)
            }

            // 3. State save karo
            prefs.edit().putBoolean(KEY_LOCKED, false).apply()

            Log.d(TAG, "Device UNLOCKED")
            true
        } catch (e: Exception) {
            Log.e(TAG, "Unlock failed: ${e.message}")
            false
        }
    }

    // ── Reboot ke baad lock wapas lagao ────────────────────────────────────
    fun reapplyLockAfterBoot() {
        if (!isCurrentlyLocked()) return
        try {
            if (!isDeviceOwner()) return
            dpm.setLockTaskPackages(adminComponent, arrayOf(context.packageName))
            dpm.setStatusBarDisabled(adminComponent, true)
            dpm.setCameraDisabled(adminComponent, true)
            suspendAllApps(suspend = true)
            Log.d(TAG, "Lock reapplied after boot")
        } catch (e: Exception) {
            Log.e(TAG, "Reapply lock failed: ${e.message}")
        }
    }

    // ── Sab apps suspend/resume ─────────────────────────────────────────────
    private fun suspendAllApps(suspend: Boolean) {
        if (!isDeviceOwner()) return
        try {
            val pm = context.packageManager
            val installedApps = pm.getInstalledPackages(PackageManager.GET_META_DATA)
                .map { it.packageName }
                .filter { pkg ->
                    pkg != context.packageName &&   // hamari app nahi
                    pkg !in ESSENTIAL_APPS &&        // calls nahi
                    !pkg.startsWith("com.android.") || // system apps skip
                    pkg == "com.android.chrome"      // browser suspend karo
                }
                .toTypedArray()

            dpm.setPackagesSuspended(adminComponent, installedApps, suspend)
            Log.d(TAG, "${if (suspend) "Suspended" else "Resumed"} ${installedApps.size} apps")
        } catch (e: Exception) {
            Log.e(TAG, "suspendAllApps failed: ${e.message}")
        }
    }

    // ── EMI poori ho gayi - device permanently free karo ───────────────────
    fun releaseDevice(): Boolean {
        return try {
            unlockDevice()
            if (isDeviceOwner()) {
                dpm.clearDeviceOwnerApp(context.packageName)
            }
            Log.d(TAG, "Device RELEASED - sab EMI complete!")
            true
        } catch (e: Exception) {
            Log.e(TAG, "Release failed: ${e.message}")
            false
        }
    }

    // ── Kiosk mode (lock screen pe startLockTask ke liye) ──────────────────
    fun startKioskMode(): Boolean {
        return try {
            if (isDeviceOwner()) {
                dpm.setLockTaskPackages(adminComponent, arrayOf(context.packageName))
            }
            true
        } catch (e: Exception) { false }
    }
}
