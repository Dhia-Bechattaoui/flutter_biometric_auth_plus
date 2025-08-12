import 'package:flutter/services.dart';

import 'exceptions/biometric_exception.dart';
import 'models/auth_result.dart';
import 'models/biometric_type.dart';

/// Enhanced biometric authentication with fallback options and better error handling.
/// Uses platform channels for cross-platform compatibility.
class BiometricAuth {
  static const MethodChannel _channel = MethodChannel('biometric_auth_plus');

  /// Private constructor to prevent instantiation
  BiometricAuth._();

  /// Checks if biometric authentication is available on the device
  static Future<bool> isBiometricsAvailable() async {
    try {
      final bool result = await _channel.invokeMethod('isBiometricsAvailable');
      return result;
    } on PlatformException {
      // Handle platform-specific errors gracefully
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Gets the list of available biometric types on the device
  static Future<List<BiometricAuthType>> getAvailableBiometrics() async {
    try {
      final List<dynamic> result =
          await _channel.invokeMethod('getAvailableBiometrics');
      final List<BiometricAuthType> availableBiometrics = <BiometricAuthType>[];

      for (final String biometric in result) {
        switch (biometric) {
          case 'fingerprint':
            availableBiometrics.add(BiometricAuthType.fingerprint);
            break;
          case 'face':
            availableBiometrics.add(BiometricAuthType.face);
            break;
          case 'iris':
            availableBiometrics.add(BiometricAuthType.iris);
            break;
          default:
            break;
        }
      }

      return availableBiometrics;
    } on PlatformException {
      // Return empty list if platform doesn't support biometrics
      return <BiometricAuthType>[];
    } catch (e) {
      return <BiometricAuthType>[];
    }
  }

  /// Authenticates using biometrics with enhanced error handling
  static Future<AuthResult> authenticate({
    required String reason,
    BiometricAuthType? preferredBiometricType,
  }) async {
    try {
      // Check if biometrics are available
      if (!await isBiometricsAvailable()) {
        throw BiometricException.biometricsNotAvailable();
      }

      // Get available biometrics
      final List<BiometricAuthType> availableBiometrics =
          await getAvailableBiometrics();
      if (availableBiometrics.isEmpty) {
        throw BiometricException.biometricsNotAvailable(
          message: 'No biometric authentication methods are available',
        );
      }

      // Check if preferred biometric type is available
      if (preferredBiometricType != null &&
          preferredBiometricType != BiometricAuthType.any &&
          !availableBiometrics.contains(preferredBiometricType)) {
        throw BiometricException.biometricsNotAvailable(
          message:
              'Preferred biometric type ${preferredBiometricType.displayName} is not available',
        );
      }

      // Perform authentication via platform channel
      final Map<String, dynamic> result =
          await _channel.invokeMethod('authenticate', {
        'reason': reason,
        'preferredBiometricType': preferredBiometricType?.identifier,
      });

      final bool success = result['success'] ?? false;
      final String? biometricType = result['biometricType'];
      final Map<String, dynamic> data =
          Map<String, dynamic>.from(result['data'] ?? {});

      if (success) {
        // Determine which biometric type was used
        final BiometricAuthType usedBiometricType =
            _parseBiometricType(biometricType) ??
                (availableBiometrics.length == 1
                    ? availableBiometrics.first
                    : BiometricAuthType.any);

        return AuthResult.success(
          biometricType: usedBiometricType,
          data: {
            'availableBiometrics':
                availableBiometrics.map((b) => b.identifier).toList(),
            'preferredType': preferredBiometricType?.identifier,
            ...data,
          },
        );
      } else {
        return AuthResult.failure(
          biometricType: preferredBiometricType ?? BiometricAuthType.any,
          data: {
            'availableBiometrics':
                availableBiometrics.map((b) => b.identifier).toList(),
            'preferredType': preferredBiometricType?.identifier,
            'reason': data['reason'] ?? 'Authentication failed',
            ...data,
          },
        );
      }
    } on PlatformException catch (e) {
      // Handle platform-specific errors
      switch (e.code) {
        case 'NotAvailable':
          throw BiometricException.biometricsNotAvailable(
            message: 'Biometric authentication is not available: ${e.message}',
            details: {'platformCode': e.code, 'platformMessage': e.message},
          );
        case 'NotEnrolled':
          throw BiometricException.biometricsNotAvailable(
            message: 'No biometrics enrolled on this device',
            details: {'platformCode': e.code, 'platformMessage': e.message},
          );
        case 'PasscodeNotSet':
          throw BiometricException.biometricsNotAvailable(
            message: 'Device passcode is not set',
            details: {'platformCode': e.code, 'platformMessage': e.message},
          );
        case 'LockedOut':
          throw BiometricException.authenticationFailed(
            message: 'Biometric authentication is temporarily locked out',
            details: {'platformCode': e.code, 'platformMessage': e.message},
          );
        case 'PermanentlyLockedOut':
          throw BiometricException.authenticationFailed(
            message: 'Biometric authentication is permanently locked out',
            details: {'platformCode': e.code, 'platformMessage': e.message},
          );
        case 'UserCancel':
          return AuthResult.failure(
            biometricType: preferredBiometricType ?? BiometricAuthType.any,
            data: {
              'reason': 'User cancelled authentication',
              'platformCode': e.code,
            },
          );
        default:
          throw BiometricException.authenticationFailed(
            message: 'Authentication failed: ${e.message}',
            details: {'platformCode': e.code, 'platformMessage': e.message},
          );
      }
    } catch (e) {
      throw BiometricException.authenticationFailed(
        message: 'Unexpected error during authentication: $e',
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
      // First try biometric authentication
      return await authenticate(
        reason: reason,
        preferredBiometricType: preferredBiometricType,
      );
    } on BiometricException catch (e) {
      // If biometrics fail, try device passcode via platform channel
      try {
        final Map<String, dynamic> result =
            await _channel.invokeMethod('authenticateWithPasscode', {
          'reason': reason,
        });

        final bool success = result['success'] ?? false;
        final Map<String, dynamic> data =
            Map<String, dynamic>.from(result['data'] ?? {});

        if (success) {
          return AuthResult.success(
            biometricType: BiometricAuthType.none,
            data: {
              'fallbackUsed': true,
              'fallbackType': 'device_passcode',
              'originalError': e.error.toJson(),
              ...data,
            },
          );
        } else {
          return AuthResult.failure(
            biometricType: BiometricAuthType.none,
            data: {
              'fallbackUsed': true,
              'fallbackType': 'device_passcode',
              'fallbackFailed': true,
              'originalError': e.error.toJson(),
              ...data,
            },
          );
        }
      } catch (fallbackError) {
        return AuthResult.failure(
          biometricType: BiometricAuthType.none,
          data: {
            'fallbackUsed': true,
            'fallbackType': 'device_passcode',
            'fallbackFailed': true,
            'fallbackError': fallbackError.toString(),
            'originalError': e.error.toJson(),
          },
        );
      }
    }
  }

  /// Checks if the device supports biometric authentication
  static Future<bool> isDeviceSupported() async {
    try {
      final bool result = await _channel.invokeMethod('isDeviceSupported');
      return result;
    } on PlatformException {
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Gets the device's biometric strength
  static Future<String> getBiometricStrength() async {
    try {
      final List<BiometricAuthType> availableBiometrics =
          await getAvailableBiometrics();

      if (availableBiometrics.isEmpty) {
        return 'None';
      }

      if (availableBiometrics.contains(BiometricAuthType.iris)) {
        return 'Strong';
      } else if (availableBiometrics.contains(BiometricAuthType.face)) {
        return 'Medium';
      } else if (availableBiometrics.contains(BiometricAuthType.fingerprint)) {
        return 'Standard';
      }

      return 'Unknown';
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Helper method to parse biometric type from platform response
  static BiometricAuthType? _parseBiometricType(String? type) {
    if (type == null) return null;

    switch (type) {
      case 'fingerprint':
        return BiometricAuthType.fingerprint;
      case 'face':
        return BiometricAuthType.face;
      case 'iris':
        return BiometricAuthType.iris;
      default:
        return null;
    }
  }
}
