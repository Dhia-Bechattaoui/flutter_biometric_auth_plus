import '../models/auth_error.dart';

/// Exception thrown when biometric authentication fails or encounters an error.
class BiometricException implements Exception {
  /// The authentication error that caused this exception
  final AuthError error;

  /// Creates a BiometricException with the given error
  const BiometricException(this.error);

  /// Creates a BiometricException for when biometrics are not available
  factory BiometricException.biometricsNotAvailable({
    String? message,
    Map<String, dynamic>? details,
  }) {
    return BiometricException(
      AuthError.biometricsNotAvailable(
        message: message,
        details: details,
      ),
    );
  }

  /// Creates a BiometricException for authentication failure
  factory BiometricException.authenticationFailed({
    String? message,
    Map<String, dynamic>? details,
  }) {
    return BiometricException(
      AuthError.authenticationFailed(
        message: message,
        details: details,
      ),
    );
  }

  /// Creates a BiometricException for permission denied
  factory BiometricException.permissionDenied({
    String? message,
    Map<String, dynamic>? details,
  }) {
    return BiometricException(
      AuthError.permissionDenied(
        message: message,
        details: details,
      ),
    );
  }

  @override
  String toString() {
    return 'BiometricException: ${error.message} (${error.code})';
  }

  /// Returns the error code
  String get code => error.code;

  /// Returns the error message
  String get message => error.message;

  /// Returns additional error details
  Map<String, dynamic>? get details => error.details;
}
