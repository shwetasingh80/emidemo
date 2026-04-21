package com.emi_locker.emi_locker

import android.content.Context
import android.util.Log
import androidx.work.*
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.TimeUnit

/**
 * EMI Check Worker - Daily background job
 *
 * Har 12 ghante mein server se check karta hai:
 * - EMI due hai ya nahi
 * - Payment aaya ya nahi
 * - Device lock/unlock karna hai ya nahi
 */
class EmiCheckWorker(
    private val context: Context,
    params: WorkerParameters
) : CoroutineWorker(context, params) {

    companion object {
        private const val TAG = "EmiCheckWorker"
        private const val SERVER_URL = "https://api.yourserver.com/v1"
    }

    override suspend fun doWork(): Result {
        Log.d(TAG, "EMI Check Worker started")

        val prefs = context.getSharedPreferences("emi_dpc", Context.MODE_PRIVATE)
        val deviceId = prefs.getString("device_id", null) ?: return Result.failure()
        val authToken = prefs.getString("auth_token", null) ?: return Result.failure()

        return try {
            val emiStatus = checkEmiStatus(deviceId, authToken)

            Log.d(TAG, "EMI Status: $emiStatus")

            val dpcManager = EmiDpcManager(context)

            when (emiStatus["action"]) {

                "LOCK" -> {
                    prefs.edit().putBoolean("device_locked", true).apply()
                    dpcManager.lockDevice()
                    Log.d(TAG, "Device LOCKED due to overdue EMI")
                }

                "UNLOCK" -> {
                    prefs.edit().putBoolean("device_locked", false).apply()
                    dpcManager.unlockDevice()
                    Log.d(TAG, "Device UNLOCKED - payment received")
                }

                "RELEASE" -> {
                    // Sab EMI complete - device free karo
                    prefs.edit().putBoolean("device_locked", false).apply()
                    dpcManager.releaseDevice()
                    Log.d(TAG, "Device RELEASED - all EMIs paid!")
                    // Iske baad schedule cancel karo
                    WorkManager.getInstance(context).cancelUniqueWork("emi_check")
                }

                else -> {
                    // "OK" - sab theek hai, kuch mat karo
                    Log.d(TAG, "EMI status OK - no action needed")
                }
            }

            Result.success()
        } catch (e: Exception) {
            Log.e(TAG, "EMI check failed: ${e.message}")
            // Retry 3 baar
            if (runAttemptCount < 3) Result.retry() else Result.failure()
        }
    }

    private suspend fun checkEmiStatus(
        deviceId: String,
        authToken: String
    ): Map<String, String> = withContext(Dispatchers.IO) {
        val url = URL("$SERVER_URL/device/$deviceId/emi-status")
        val connection = url.openConnection() as HttpURLConnection

        try {
            connection.requestMethod = "GET"
            connection.setRequestProperty("Authorization", "Bearer $authToken")
            connection.setRequestProperty("Content-Type", "application/json")
            connection.connectTimeout = 15000
            connection.readTimeout = 15000

            if (connection.responseCode == 200) {
                val response = connection.inputStream.bufferedReader().readText()
                val json = JSONObject(response)

                mapOf(
                    "action" to json.optString("action", "OK"),
                    "due_amount" to json.optString("due_amount", "0"),
                    "due_date" to json.optString("due_date", ""),
                    "message" to json.optString("message", "")
                )
            } else {
                mapOf("action" to "OK") // Network issue - default safe state
            }
        } finally {
            connection.disconnect()
        }
    }
}

/**
 * WorkManager Scheduler
 * Periodic EMI check schedule karo
 */
object EmiWorkScheduler {

    fun scheduleEmiCheck(context: Context) {
        // Har 12 ghante mein check karo
        val periodicWork = PeriodicWorkRequestBuilder<EmiCheckWorker>(
            12, TimeUnit.HOURS,
            1, TimeUnit.HOURS  // Flex interval
        )
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.CONNECTED)
                    .build()
            )
            .setBackoffCriteria(
                BackoffPolicy.EXPONENTIAL,
                30, TimeUnit.MINUTES
            )
            .build()

        WorkManager.getInstance(context).enqueueUniquePeriodicWork(
            "emi_check",
            ExistingPeriodicWorkPolicy.KEEP,
            periodicWork
        )

        Log.d("EmiWorkScheduler", "EMI check scheduled every 12 hours")
    }

    fun cancelEmiCheck(context: Context) {
        WorkManager.getInstance(context).cancelUniqueWork("emi_check")
    }

    // Ek baar turant check karo (payment ke baad)
    fun checkNow(context: Context) {
        val oneTimeWork = OneTimeWorkRequestBuilder<EmiCheckWorker>()
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.CONNECTED)
                    .build()
            )
            .build()

        WorkManager.getInstance(context).enqueue(oneTimeWork)
    }
}
