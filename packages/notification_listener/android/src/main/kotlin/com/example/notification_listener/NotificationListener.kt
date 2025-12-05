package com.example.notification_listener

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.content.Intent
import android.os.IBinder
import android.util.Log

class NotificationListener : NotificationListenerService() {

    companion object {
        const val TAG = "NotificationListener"
    }

    override fun onBind(intent: Intent?): IBinder? {
        Log.d(TAG, "Service Bound")
        return super.onBind(intent)
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        Log.d(TAG, "onNotificationPosted called")

        val packageName = sbn.packageName
        val extras = sbn.notification.extras
        val title = extras.getString("android.title")
        val text = extras.getCharSequence("android.text")?.toString()
        val bigText = extras.getCharSequence("android.bigText")?.toString()
        
        // Extract Icon
        var iconBase64: String? = null
        try {
            val pm = applicationContext.packageManager
            val appIcon = pm.getApplicationIcon(packageName)
            val bitmap = (appIcon as? android.graphics.drawable.BitmapDrawable)?.bitmap 
                ?: run {
                    val width = appIcon.intrinsicWidth.coerceAtLeast(1)
                    val height = appIcon.intrinsicHeight.coerceAtLeast(1)
                    val bitmap = android.graphics.Bitmap.createBitmap(width, height, android.graphics.Bitmap.Config.ARGB_8888)
                    val canvas = android.graphics.Canvas(bitmap)
                    appIcon.setBounds(0, 0, canvas.width, canvas.height)
                    appIcon.draw(canvas)
                    bitmap
                }
            
            val stream = java.io.ByteArrayOutputStream()
            bitmap.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, stream)
            iconBase64 = android.util.Base64.encodeToString(stream.toByteArray(), android.util.Base64.NO_WRAP)
        } catch (e: Exception) {
            Log.e(TAG, "Error extracting icon", e)
        }

        // Extract Notification Image (Picture)
        var pictureBase64: String? = null
        try {
            val picture = extras.getParcelable<android.graphics.Bitmap>("android.picture")
            if (picture != null) {
                val stream = java.io.ByteArrayOutputStream()
                picture.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, stream)
                pictureBase64 = android.util.Base64.encodeToString(stream.toByteArray(), android.util.Base64.NO_WRAP)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error extracting picture", e)
        }

        Log.d(TAG, "Notification from $packageName: $title - $text")

        // Send data directly to Singleton
        val data = mapOf(
            "package" to packageName,
            "title" to title,
            "text" to (bigText ?: text),
            "icon" to iconBase64,
            "image" to pictureBase64,
            "timestamp" to sbn.postTime
        )
        NotificationStreamHandler.sendNotification(data)
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification) {
        // Handle removal if needed
    }
}
