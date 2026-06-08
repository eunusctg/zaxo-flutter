package com.zaxo.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat

/**
 * Helper class for creating and managing notification channels.
 *
 * On Android 8.0+ (API 26+), notifications must be posted to a
 * notification channel. This helper creates the default channels
 * used by Zaxo.
 */
object NotificationChannelHelper {

    // Channel IDs - must match values in strings.xml
    const val CHANNEL_MESSAGES = "zaxo_messages"
    const val CHANNEL_CALLS = "zaxo_calls"
    const val CHANNEL_STATUSES = "zaxo_statuses"
    const val CHANNEL_GROUPS = "zaxo_groups"

    /**
     * Create all default notification channels for the app.
     * Safe to call multiple times – channels are only created once.
     */
    fun createDefaultChannels(context: Context) {
        createChannel(
            context = context,
            channelId = CHANNEL_MESSAGES,
            channelName = "Zaxo Messages",
            channelDescription = "Notifications for incoming messages and chat updates",
            importance = NotificationManager.IMPORTANCE_HIGH,
        )

        createChannel(
            context = context,
            channelId = CHANNEL_CALLS,
            channelName = "Zaxo Calls",
            channelDescription = "Notifications for incoming voice and video calls",
            importance = NotificationManager.IMPORTANCE_HIGH,
        )

        createChannel(
            context = context,
            channelId = CHANNEL_STATUSES,
            channelName = "Zaxo Statuses",
            channelDescription = "Notifications for new status updates from your contacts",
            importance = NotificationManager.IMPORTANCE_DEFAULT,
        )

        createChannel(
            context = context,
            channelId = CHANNEL_GROUPS,
            channelName = "Zaxo Groups",
            channelDescription = "Notifications for group chat activity",
            importance = NotificationManager.IMPORTANCE_HIGH,
        )
    }

    /**
     * Create a single notification channel.
     */
    fun createChannel(
        context: Context,
        channelId: String,
        channelName: String,
        channelDescription: String,
        importance: Int = NotificationManager.IMPORTANCE_DEFAULT,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                channelName,
                importance,
            ).apply {
                description = channelDescription
                enableLights(true)
                lightColor = 0x7C3AED // Zaxo purple
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 200, 100, 200)

                // Show badge on launcher icon
                setShowBadge(true)

                // Allow notification to appear on lock screen
                lockscreenVisibility = NotificationCompat.VISIBILITY_PRIVATE
            }

            val notificationManager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
}
