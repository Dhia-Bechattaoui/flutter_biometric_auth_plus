/// Enum representing different types of biometric authentication available on the device.
enum BiometricAuthType {
  /// Fingerprint authentication
  fingerprint,

  /// Face recognition authentication
  face,

  /// Iris recognition authentication
  iris,

  /// Any available biometric method
  any,

  /// No biometric authentication available
  none,
}

/// Extension methods for BiometricAuthType
extension BiometricAuthTypeExtension on BiometricAuthType {
  /// Returns a human-readable string representation of the biometric type
  String get displayName {
    switch (this) {
      case BiometricAuthType.fingerprint:
        return 'Fingerprint';
      case BiometricAuthType.face:
        return 'Face Recognition';
      case BiometricAuthType.iris:
        return 'Iris Recognition';
      case BiometricAuthType.any:
        return 'Biometric';
      case BiometricAuthType.none:
        return 'None';
    }
  }

  /// Returns a short identifier for the biometric type
  String get identifier {
    switch (this) {
      case BiometricAuthType.fingerprint:
        return 'fingerprint';
      case BiometricAuthType.face:
        return 'face';
      case BiometricAuthType.iris:
        return 'iris';
      case BiometricAuthType.any:
        return 'any';
      case BiometricAuthType.none:
        return 'none';
    }
  }
}
