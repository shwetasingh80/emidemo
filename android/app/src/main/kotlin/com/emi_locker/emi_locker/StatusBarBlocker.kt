package com.emi_locker.emi_locker

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.util.Log

/**
 * Status bar ke upar ek invisible overlay lagao
 * Taaki user notification panel pull-down na kar sake
 */
object StatusBarBlocker {

    private const val TAG = "StatusBarBlocker"
    private var overlayView: View? = null

    fun block(context: Context) {
        if (overlayView != null) return
        try {
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                getStatusBarHeight(context),
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            ).apply {
                gravity = Gravity.TOP or Gravity.START
            }

            val view = View(context).apply {
                setBackgroundColor(Color.TRANSPARENT)
                // Touch events consume karo - pull down nahi hoga
                setOnTouchListener { _, _ -> true }
            }

            wm.addView(view, params)
            overlayView = view
            Log.d(TAG, "Status bar blocked")
        } catch (e: Exception) {
            Log.e(TAG, "block failed: ${e.message}")
        }
    }

    fun unblock(context: Context) {
        try {
            overlayView?.let {
                val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
                wm.removeView(it)
                overlayView = null
                Log.d(TAG, "Status bar unblocked")
            }
        } catch (e: Exception) {
            Log.e(TAG, "unblock failed: ${e.message}")
        }
    }

    private fun getStatusBarHeight(context: Context): Int {
        val resId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resId > 0) context.resources.getDimensionPixelSize(resId) else 60
    }
}
