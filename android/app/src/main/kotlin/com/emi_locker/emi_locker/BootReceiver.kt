package com.emi_locker.emi_locker

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.UserManager
import android.util.Log

class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        Log.d("EmiBootReceiver", "Boot completed - lock check kar raha hoon")

        // Safe Mode check — agar safe mode mein hai to home screen pe bhejo
        val userManager = context.getSystemService(Context.USER_SERVICE) as UserManager
        if (userManager.isUserAGoat.not() && isSafeMode(context)) {
            Log.d("EmiBootReceiver", "Safe mode detected - home pe redirect")
            val home = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_HOME)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(home)
            return
        }

        // Reboot ke baad bhi lock wapas lagao - user bypass nahi kar sakta
        EmiDpcManager(context).reapplyLockAfterBoot()

        // Background EMI check bhi restart karo
        EmiWorkScheduler.scheduleEmiCheck(context)

        // Agar locked tha to service bhi restart karo
        val isLocked = context.getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
            .getBoolean("device_locked", false)
        if (isLocked) LockEnforcerService.start(context)
    }

    private fun isSafeMode(context: Context): Boolean {
        return try {
            val pm = context.packageManager
            // Safe mode mein third party apps disable hoti hain
            // Agar apna app disabled hai to safe mode hai
            !pm.getApplicationInfo(context.packageName, 0).enabled
        } catch (e: Exception) {
            false
        }
    }
}
