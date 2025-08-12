/// Represents an error that occurred during biometric authentication.
class AuthError {
  /// The error code
  final String code;

  /// Human-readable error message
  final String message;

  /// Additional error details
  final Map<String, dynamic>? details;

  /// The timestamp when the error occurred
  final DateTime timestamp;

  /// Creates an AuthError instance
  AuthError({
    required this.code,
    required this.message,
    this.details,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Creates an AuthError for when biometrics are not available
  factory AuthError.biometricsNotAvailable({
    String? message,
    Map<String, dynamic>? details,
  }) {
    return AuthError(
      code: 'BIOMETRICS_NOT_AVAILABLE',
      message:
          message ?? 'Biometric authentication is not available on this device',
      details: details,
    );
  }

  /// Creates an AuthError for authentication failure
  factory AuthError.authenticationFailed({
    String? message,
    Map<String, dynamic>? details,
  }) {
    return AuthError(
      code: 'AUTHENTICATION_FAILED',
      message: message ?? 'Biometric authentication failed',
      details: details,
    );
  }

  /// Creates an AuthError for permission denied
  factory AuthError.permissionDenied({
    String? message,
    Map<String, dynamic>? details,
  }) {
    return AuthError(
      code: 'PERMISSION_DENIED',
      message: message ?? 'Permission to use biometrics was denied',
      details: details,
    );
  }

  @override
  String toString() {
    return 'AuthError(code: $code, message: $message, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthError &&
        other.code == code &&
        other.message == message &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return Object.hash(code, message, timestamp);
  }

  /// Converts the AuthError to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
