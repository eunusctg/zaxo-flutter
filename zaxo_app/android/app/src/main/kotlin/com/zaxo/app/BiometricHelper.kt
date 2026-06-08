package com.zaxo.app

import android.content.Context
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators

/**
 * Helper class for checking biometric authentication availability.
 *
 * Uses AndroidX Biometric library to determine if the device
 * supports biometric auth (fingerprint, face, iris) and whether
 * the user has enrolled biometric credentials.
 */
object BiometricHelper {

    /**
     * Check if biometric authentication is available on this device.
     *
     * Returns true if:
     * - The device has biometric hardware
     * - The user has enrolled at least one biometric credential
     * - The app has the USE_BIOMETRIC permission
     */
    fun canAuthenticate(context: Context): Boolean {
        val biometricManager = BiometricManager.from(context)
        return biometricManager.canAuthenticate(
            Authenticators.BIOMETRIC_STRONG or Authenticators.BIOMETRIC_WEAK
        ) == BiometricManager.BIOMETRIC_SUCCESS
    }

    /**
     * Get a human-readable status string for biometric availability.
     */
    fun getAuthenticationStatus(context: Context): String {
        val biometricManager = BiometricManager.from(context)
        return when (biometricManager.canAuthenticate(
            Authenticators.BIOMETRIC_STRONG or Authenticators.BIOMETRIC_WEAK
        )) {
            BiometricManager.BIOMETRIC_SUCCESS ->
                "Biometric authentication is available"
            BiometricManager.BIOMETRIC_STATUS_UNKNOWN ->
                "Biometric status is unknown"
            BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE ->
                "No biometric hardware available"
            BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE ->
                "Biometric hardware is currently unavailable"
            BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED ->
                "No biometric credentials enrolled"
            BiometricManager.BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED ->
                "Security update required for biometric authentication"
            BiometricManager.BIOMETRIC_ERROR_UNSUPPORTED ->
                "Biometric authentication is not supported"
            else ->
                "Unknown biometric status"
        }
    }
}
