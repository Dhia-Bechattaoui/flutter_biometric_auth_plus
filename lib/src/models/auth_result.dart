import 'biometric_type.dart';

/// Represents the result of a biometric authentication operation.
class AuthResult {
  /// Whether the authentication was successful
  final bool isSuccess;

  /// The biometric type used for authentication
  final BiometricAuthType biometricType;

  /// Additional data returned from the authentication
  final Map<String, dynamic>? data;

  /// Timestamp when the authentication occurred
  final DateTime timestamp;

  /// Creates an AuthResult instance
  AuthResult({
    required this.isSuccess,
    required this.biometricType,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Creates a successful authentication result
  factory AuthResult.success({
    required BiometricAuthType biometricType,
    Map<String, dynamic>? data,
    DateTime? timestamp,
  }) {
    return AuthResult(
      isSuccess: true,
      biometricType: biometricType,
      data: data,
      timestamp: timestamp,
    );
  }

  /// Creates a failed authentication result
  factory AuthResult.failure({
    required BiometricAuthType biometricType,
    Map<String, dynamic>? data,
    DateTime? timestamp,
  }) {
    return AuthResult(
      isSuccess: false,
      biometricType: biometricType,
      data: data,
      timestamp: timestamp,
    );
  }

  @override
  String toString() {
    return 'AuthResult(isSuccess: $isSuccess, biometricType: $biometricType, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthResult &&
        other.isSuccess == isSuccess &&
        other.biometricType == biometricType &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return Object.hash(isSuccess, biometricType, timestamp);
  }
}
