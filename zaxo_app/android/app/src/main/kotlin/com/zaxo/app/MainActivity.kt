package com.zaxo.app

import android.content.Intent
import android.os.Bundle
import android.os.PersistableBundle
import androidx.multidex.MultiDex
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val NOTIFICATION_CHANNEL = "com.zaxo.app/notifications"
        private const val METHOD_CREATE_CHANNEL = "createNotificationChannel"
        private const val METHOD_GET_INTENT_DATA = "getIntentData"
        private const val METHOD_CHECK_BIOMETRIC = "checkBiometricAvailability"
    }

    private var initialIntentData: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        MultiDex.install(this)
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIntent(intent)
        sendIntentToFlutter(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ─── Notification Method Channel ──────────────────────────────────
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, NOTIFICATION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    METHOD_CREATE_CHANNEL -> {
                        try {
                            val channelId = call.argument<String>("channelId")
                            val channelName = call.argument<String>("channelName")
                            val channelDescription = call.argument<String>("channelDescription")
                            val importance = call.argument<Int>("importance") ?: 4 // DEFAULT

                            NotificationChannelHelper.createChannel(
                                context = this,
                                channelId = channelId ?: "zaxo_messages",
                                channelName = channelName ?: "Zaxo Messages",
                                channelDescription = channelDescription ?: "Message notifications",
                                importance = importance,
                            )
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("CHANNEL_ERROR", e.message, null)
                        }
                    }

                    METHOD_GET_INTENT_DATA -> {
                        result.success(initialIntentData)
                    }

                    METHOD_CHECK_BIOMETRIC -> {
                        try {
                            val canAuthenticate = BiometricHelper.canAuthenticate(this)
                            result.success(canAuthenticate)
                        } catch (e: Exception) {
                            result.error("BIOMETRIC_ERROR", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        // Create default notification channels on app start
        NotificationChannelHelper.createDefaultChannels(this)
    }

    // ─── Deep Link / Intent Handling ───────────────────────────────────────

    private fun handleIntent(intent: Intent?) {
        intent?.let {
            // Handle deep links (zaxo:// scheme)
            if (Intent.ACTION_VIEW == it.action) {
                it.data?.let { uri ->
                    initialIntentData = uri.toString()
                }
            }
            // Handle share intents
            else if (Intent.ACTION_SEND == it.action && "text/plain" == it.type) {
                initialIntentData = it.getStringExtra(Intent.EXTRA_TEXT)
            }
        }
    }

    private fun sendIntentToFlutter(intent: Intent?) {
        intent?.let {
            if (Intent.ACTION_VIEW == it.action) {
                it.data?.let { uri ->
                    flutterEngine?.let { engine ->
                        MethodChannel(
                            engine.dartExecutor.binaryMessenger,
                            NOTIFICATION_CHANNEL
                        ).invokeMethod("onDeepLink", uri.toString())
                    }
                }
            }
        }
    }
}
