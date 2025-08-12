// Import the types first
import 'src/biometric_auth.dart' as native_impl;
import 'src/models/auth_result.dart';
import 'src/models/biometric_type.dart';
import 'src/stub_biometric_auth.dart' as stub_impl;

export 'src/exceptions/biometric_exception.dart';
export 'src/models/auth_error.dart';
export 'src/models/auth_result.dart';
export 'src/models/biometric_type.dart';

/// Enhanced biometric authentication with fallback options and better error handling.
/// Uses platform channels for cross-platform compatibility and automatically falls back
/// to web-compatible implementation when native methods are not available.
///
/// This class provides a unified interface for biometric authentication across all platforms:
/// - **Android**: Uses BiometricManager and BiometricPrompt APIs
/// - **iOS**: Uses LocalAuthentication framework
/// - **Windows**: Uses Windows Hello APIs
/// - **macOS**: Uses LocalAuthentication framework
/// - **Linux**: Uses PAM and Linux-specific biometric methods
/// - **Web**: Uses WebAuthn API with WASM compatibility
class BiometricAuth {
  /// Checks if biometric authentication is available on the device.
  ///
  /// This method automatically tries the native implementation first,
  /// and falls back to the web-compatible implementation if needed.
  ///
  /// Returns `true` if biometric authentication is available, `false` otherwise.
  static Future<bool> isBiometricsAvailable() async {
    try {
      // Try to use the native implementation first
      return await native_impl.BiometricAuth.isBiometricsAvailable();
    } catch (e) {
      // Fallback to stub implementation for web/WASM
      return await stub_impl.StubBiometricAuth.isBiometricsAvailable();
    }
  }

  /// Gets the list of available biometric types on the device.
  ///
  /// This method automatically tries the native implementation first,
  /// and falls back to the web-compatible implementation if needed.
  ///
  /// Returns a list of available biometric authentication types.
  static Future<List<BiometricAuthType>> getAvailableBiometrics() async {
    try {
      return await native_impl.BiometricAuth.getAvailableBiometrics();
    } catch (e) {
      return await stub_impl.StubBiometricAuth.getAvailableBiometrics();
    }
  }

  /// Authenticates using biometrics with enhanced error handling.
  ///
  /// This method automatically tries the native implementation first,
  /// and falls back to the web-compatible implementation if needed.
  ///
  /// [reason] is the message displayed to the user during authentication.
  /// [preferredBiometricType] is the preferred biometric type to use, if available.
  ///
  /// Returns an [AuthResult] indicating success or failure.
  static Future<AuthResult> authenticate({
    required String reason,
    BiometricAuthType? preferredBiometricType,
  }) async {
    try {
      return await native_impl.BiometricAuth.authenticate(
        reason: reason,
        preferredBiometricType: preferredBiometricType,
      );
    } catch (e) {
      return await stub_impl.StubBiometricAuth.authenticate(
        reason: reason,
        preferredBiometricType: preferredBiometricType,
      );
    }
  }

  /// Authenticates with fallback to device passcode if biometrics fail.
  ///
  /// This method automatically tries the native implementation first,
  /// and falls back to the web-compatible implementation if needed.
  ///
  /// [reason] is the message displayed to the user during authentication.
  /// [preferredBiometricType] is the preferred biometric type to use, if available.
  ///
  /// Returns an [AuthResult] indicating success or failure, with fallback information.
  static Future<AuthResult> authenticateWithFallback({
    required String reason,
    BiometricAuthType? preferredBiometricType,
  }) async {
    try {
      return await native_impl.BiometricAuth.authenticateWithFallback(
        reason: reason,
        preferredBiometricType: preferredBiometricType,
      );
    } catch (e) {
      return await stub_impl.StubBiometricAuth.authenticateWithFallback(
        reason: reason,
        preferredBiometricType: preferredBiometricType,
      );
    }
  }

  /// Checks if the device supports biometric authentication.
  ///
  /// This method automatically tries the native implementation first,
  /// and falls back to the web-compatible implementation if needed.
  ///
  /// Returns `true` if the device supports biometric authentication, `false` otherwise.
  static Future<bool> isDeviceSupported() async {
    try {
      return await native_impl.BiometricAuth.isDeviceSupported();
    } catch (e) {
      return await stub_impl.StubBiometricAuth.isDeviceSupported();
    }
  }

  /// Gets the device's biometric strength.
  ///
  /// This method automatically tries the native implementation first,
  /// and falls back to the web-compatible implementation if needed.
  ///
  /// Returns a string indicating the biometric strength: 'None', 'Standard', 'Medium', or 'Strong'.
  static Future<String> getBiometricStrength() async {
    try {
      return await native_impl.BiometricAuth.getBiometricStrength();
    } catch (e) {
      return await stub_impl.StubBiometricAuth.getBiometricStrength();
    }
  }
}
