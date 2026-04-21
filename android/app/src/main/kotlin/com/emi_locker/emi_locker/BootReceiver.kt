package com.emi_locker.emi_locker

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        Log.d("EmiBootReceiver", "Boot completed - lock check kar raha hoon")

        // Reboot ke baad bhi lock wapas lagao - user bypass nahi kar sakta
        EmiDpcManager(context).reapplyLockAfterBoot()

        // Background EMI check bhi restart karo
        EmiWorkScheduler.scheduleEmiCheck(context)

        // Agar locked tha to service bhi restart karo
        val isLocked = context.getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
            .getBoolean("device_locked", false)
        if (isLocked) LockEnforcerService.start(context)
    }
}
