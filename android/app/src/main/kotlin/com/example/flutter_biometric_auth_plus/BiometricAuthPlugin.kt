package com.example.flutter_biometric_auth_plus

import android.content.Context
import android.os.Build
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.Executor
import androidx.annotation.NonNull

class BiometricAuthPlugin: FlutterPlugin, MethodCallHandler {
  private lateinit var channel : MethodChannel
  private lateinit var context: Context
  private var pendingResult: Result? = null

  override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "biometric_auth_plus")
    channel.setMethodCallHandler(this)
    context = flutterPluginBinding.applicationContext
  }

  override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
    when (call.method) {
      "isBiometricsAvailable" -> {
        val isAvailable = checkBiometricsAvailable()
        result.success(isAvailable)
      }
      "getAvailableBiometrics" -> {
        val availableBiometrics = getAvailableBiometrics()
        result.success(availableBiometrics)
      }
      "isDeviceSupported" -> {
        val isSupported = isDeviceSupported()
        result.success(isSupported)
      }
      "authenticate" -> {
        val reason = call.argument<String>("reason") ?: "Please authenticate"
        val preferredType = call.argument<String>("preferredBiometricType")
        authenticate(reason, preferredType, result)
      }
      "authenticateWithPasscode" -> {
        val reason = call.argument<String>("reason") ?: "Please enter your passcode"
        authenticateWithPasscode(reason, result)
      }
      else -> {
        result.notImplemented()
      }
    }
  }

  private fun checkBiometricsAvailable(): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
      return false
    }

    val biometricManager = BiometricManager.from(context)
    return when (biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)) {
      BiometricManager.BIOMETRIC_SUCCESS -> true
      BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE -> false
      BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE -> false
      BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> false
      else -> false
    }
  }

  private fun getAvailableBiometrics(): List<String> {
    val availableBiometrics = mutableListOf<String>()
    
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
      return availableBiometrics
    }

    val biometricManager = BiometricManager.from(context)
    val canAuthenticate = biometricManager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)
    
    if (canAuthenticate == BiometricManager.BIOMETRIC_SUCCESS) {
      // Check for fingerprint support
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
        availableBiometrics.add("fingerprint")
      }
      
      // Check for face recognition support (Android 9+)
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
        availableBiometrics.add("face")
      }
      
      // Check for iris support (Android 10+)
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        availableBiometrics.add("iris")
      }
    }

    return availableBiometrics
  }

  private fun isDeviceSupported(): Boolean {
    return Build.VERSION.SDK_INT >= Build.VERSION_CODES.M
  }

  private fun authenticate(reason: String, preferredType: String?, result: Result) {
    pendingResult = result
    
    // For now, we'll use a simple approach. In a real implementation,
    // you would need to get the current activity context
    result.success(mapOf(
      "success" to false,
      "reason" to "Authentication not implemented in this demo version",
      "data" to mapOf(
        "platform" to "Android",
        "message" to "This is a placeholder implementation"
      )
    ))
  }

  private fun authenticateWithPasscode(reason: String, result: Result) {
    // For now, we'll use a simple approach. In a real implementation,
    // you would need to get the current activity context
    result.success(mapOf(
      "success" to false,
      "reason" to "Passcode authentication not implemented in this demo version",
      "data" to mapOf(
        "platform" to "Android",
        "message" to "This is a placeholder implementation"
      )
    ))
  }

  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }
}
