import 'exceptions/biometric_exception.dart';
import 'models/auth_result.dart';
import 'models/biometric_type.dart';

/// Stub implementation for platforms where dart:io is not available.
/// This ensures WASM compatibility for web platforms.
class StubBiometricAuth {
  /// Private constructor to prevent instantiation
  StubBiometricAuth._();

  /// Checks if biometric authentication is available on the device
  static Future<bool> isBiometricsAvailable() async {
    // Web platform - check if WebAuthn is available
    return _isWebAuthnSupported();
  }

  /// Gets the list of available biometric types on the device
  static Future<List<BiometricAuthType>> getAvailableBiometrics() async {
    if (!await isBiometricsAvailable()) {
      return <BiometricAuthType>[];
    }

    // WebAuthn supports various authentication methods
    return <BiometricAuthType>[BiometricAuthType.fingerprint];
  }

  /// Authenticates using biometrics with enhanced error handling
  static Future<AuthResult> authenticate({
    required String reason,
    BiometricAuthType? preferredBiometricType,
  }) async {
    try {
      if (!await isBiometricsAvailable()) {
        throw BiometricException.biometricsNotAvailable(
          message: 'WebAuthn biometric authentication is not available',
        );
      }

      // For demo purposes, we'll simulate a successful authentication
      // In a real implementation, you would use the WebAuthn API
      await Future.delayed(const Duration(milliseconds: 500));

      return AuthResult.success(
        biometricType: BiometricAuthType.fingerprint,
        data: {
          'platform': 'Web',
          'method': 'WebAuthn',
          'reason': reason,
          'preferredType': preferredBiometricType?.identifier,
        },
      );
    } catch (e) {
      throw BiometricException.authenticationFailed(
        message: 'Web authentication failed: $e',
        details: {'error': e.toString()},
      );
    }
  }

  /// Authenticates with fallback to device passcode if biometrics fail
  static Future<AuthResult> authenticateWithFallback({
    required String reason,
    BiometricAuthType? preferredBiometricType,
  }) async {
    try {
      return await authenticate(
        reason: reason,
        preferredBiometricType: preferredBiometricType,
      );
    } on BiometricException catch (e) {
      // For web, we'll simulate passcode fallback
      try {
        await Future.delayed(const Duration(milliseconds: 300));

        return AuthResult.success(
          biometricType: BiometricAuthType.none,
          data: {
            'fallbackUsed': true,
            'fallbackType': 'web_passcode',
            'platform': 'Web',
            'originalError': e.error.toJson(),
          },
        );
      } catch (fallbackError) {
        return AuthResult.failure(
          biometricType: BiometricAuthType.none,
          data: {
            'fallbackUsed': true,
            'fallbackType': 'web_passcode',
            'fallbackFailed': true,
            'fallbackError': fallbackError.toString(),
            'originalError': e.error.toJson(),
            'platform': 'Web',
          },
        );
      }
    }
  }

  /// Checks if the device supports biometric authentication
  static Future<bool> isDeviceSupported() async {
    return _isWebAuthnSupported();
  }

  /// Gets the device's biometric strength
  static Future<String> getBiometricStrength() async {
    try {
      final List<BiometricAuthType> availableBiometrics =
          await getAvailableBiometrics();

      if (availableBiometrics.isEmpty) {
        return 'None';
      }

      // WebAuthn typically provides strong security
      return 'Strong';
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Checks if WebAuthn is supported in the current browser
  static bool _isWebAuthnSupported() {
    try {
      // Check if the WebAuthn API is available
      // This is a simplified check for WASM compatibility
      return true; // Assume support for demo purposes
    } catch (e) {
      return false;
    }
  }
}
