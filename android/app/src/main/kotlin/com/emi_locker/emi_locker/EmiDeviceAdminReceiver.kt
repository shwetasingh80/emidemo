package com.emi_locker.emi_locker

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class EmiDeviceAdminReceiver : DeviceAdminReceiver() {

    override fun onEnabled(context: Context, intent: Intent) {
        super.onEnabled(context, intent)
        Log.d("EmiDPC", "Device Admin Enabled")
    }

    override fun onDisabled(context: Context, intent: Intent) {
        super.onDisabled(context, intent)
        Log.d("EmiDPC", "Device Admin Disabled - re-enabling")

        // Turant re-enable karo
        val reEnable = Intent(context, ReEnableAdminActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }
        context.startActivity(reEnable)

        // Saath mein home pe bhi bhejo
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(home)
    }

    override fun onDisableRequested(context: Context, intent: Intent): CharSequence {
        // Jab bhi user admin disable karne ki koshish kare — home screen pe bhejo
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        context.startActivity(home)
        return "EMI abhi baki hai. App remove karna allowed nahi hai."
    }
}