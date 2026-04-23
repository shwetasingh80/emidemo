package com.emi_locker.emi_locker

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.util.Log

class EmiAccessibilityService : AccessibilityService() {

    // Ye packages uninstall/settings ke hain — inhe block karo
    private val blockedPackages = setOf(
        "com.android.settings",
        "com.miui.securitycenter",
        "com.miui.securitycenter.remote",
        "com.samsung.android.lool",
        "com.samsung.android.sm",
        "com.huawei.systemmanager",
        "com.coloros.safecenter",
        "com.vivo.permissionmanagement",
        "com.android.packageinstaller",
        "com.google.android.packageinstaller",
        "com.android.permissioncontroller"
    )

    private val dangerousTexts = setOf(
        // English
        "uninstall", "remove app", "delete app", "deactivate",
        "disable app", "force stop", "clear data", "app info",
        "device admin", "device administrators", "deactivate device admin",
        "revoke",
        // Hindi
        "अनइंस्टॉल", "डिवाइस एडमिन", "फोर्स स्टॉप", "अक्षम करें",
        "निष्क्रिय करें"
    )

    // App Info screen pe directly jaane se bhi block karo
    private val blockedActivities = setOf(
        "com.android.settings.applications.InstalledAppDetails",
        "com.android.settings.applications.AppInfoDashboardFragment",
        "com.android.settings.DeviceAdminSettings",
        "com.android.settings.applications.ManageApplications"
    )

    override fun onServiceConnected() {
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                    AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS or
                    AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS
            notificationTimeout = 100
        }
        serviceInfo = info
        Log.d("EmiAccessibility", "Service connected")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        event ?: return

        val packageName = event.packageName?.toString() ?: return
        val className = event.className?.toString() ?: ""

        // Directly blocked activity khuli — turant home pe bhejo
        if (blockedActivities.any { className.contains(it) }) {
            goHome()
            return
        }

        // Agar EMI Locker ki App Info screen khuli
        if (packageName in blockedPackages) {
            // App Info screen check — IMEI/package name se detect karo
            if (isOurAppInfoScreen() || isDangerousScreen(event)) {
                goHome()
            }
        }
    }

    private fun isOurAppInfoScreen(): Boolean {
        val root = rootInActiveWindow ?: return false
        return containsText(root, "emi locker") ||
               containsText(root, "com.emi_locker.emi_locker")
    }

    private fun isDangerousScreen(event: AccessibilityEvent): Boolean {
        val rootNode = rootInActiveWindow ?: return false
        return containsDangerousText(rootNode)
    }

    private fun containsDangerousText(node: AccessibilityNodeInfo?): Boolean {
        node ?: return false
        val text = node.text?.toString()?.lowercase() ?: ""
        val contentDesc = node.contentDescription?.toString()?.lowercase() ?: ""
        if (dangerousTexts.any { text.contains(it) || contentDesc.contains(it) }) return true
        for (i in 0 until node.childCount) {
            if (containsDangerousText(node.getChild(i))) return true
        }
        return false
    }

    private fun containsText(node: AccessibilityNodeInfo?, query: String): Boolean {
        node ?: return false
        val text = node.text?.toString()?.lowercase() ?: ""
        val contentDesc = node.contentDescription?.toString()?.lowercase() ?: ""
        if (text.contains(query) || contentDesc.contains(query)) return true
        for (i in 0 until node.childCount) {
            if (containsText(node.getChild(i), query)) return true
        }
        return false
    }

    private fun goHome() {
        Log.d("EmiAccessibility", "Dangerous screen detected - going home")
        val home = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(home)
    }

    override fun onInterrupt() {
        Log.d("EmiAccessibility", "Service interrupted")
    }
}
