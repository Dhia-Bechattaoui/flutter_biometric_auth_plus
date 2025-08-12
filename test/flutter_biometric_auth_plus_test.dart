import 'package:flutter_biometric_auth_plus/flutter_biometric_auth_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BiometricAuthType', () {
    test('should have correct display names', () {
      expect(BiometricAuthType.fingerprint.displayName, 'Fingerprint');
      expect(BiometricAuthType.face.displayName, 'Face Recognition');
      expect(BiometricAuthType.iris.displayName, 'Iris Recognition');
      expect(BiometricAuthType.any.displayName, 'Biometric');
      expect(BiometricAuthType.none.displayName, 'None');
    });

    test('should have correct identifiers', () {
      expect(BiometricAuthType.fingerprint.identifier, 'fingerprint');
      expect(BiometricAuthType.face.identifier, 'face');
      expect(BiometricAuthType.iris.identifier, 'iris');
      expect(BiometricAuthType.any.identifier, 'any');
      expect(BiometricAuthType.none.identifier, 'none');
    });
  });

  group('AuthResult', () {
    test('should create success result correctly', () {
      final result = AuthResult.success(
        biometricType: BiometricAuthType.fingerprint,
        data: {'test': 'data'},
      );

      expect(result.isSuccess, true);
      expect(result.biometricType, BiometricAuthType.fingerprint);
      expect(result.data, {'test': 'data'});
      expect(result.timestamp, isA<DateTime>());
    });

    test('should create failure result correctly', () {
      final result = AuthResult.failure(
        biometricType: BiometricAuthType.face,
        data: {'error': 'test'},
      );

      expect(result.isSuccess, false);
      expect(result.biometricType, BiometricAuthType.face);
      expect(result.data, {'error': 'test'});
      expect(result.timestamp, isA<DateTime>());
    });

    test('should handle equality correctly', () {
      final result1 =
          AuthResult.success(biometricType: BiometricAuthType.fingerprint);
      final result2 =
          AuthResult.success(biometricType: BiometricAuthType.fingerprint);
      final result3 =
          AuthResult.failure(biometricType: BiometricAuthType.fingerprint);

      expect(result1.isSuccess, equals(result2.isSuccess));
      expect(result1.biometricType, equals(result2.biometricType));
      expect(result1.isSuccess, isNot(equals(result3.isSuccess)));
    });
  });

  group('AuthError', () {
    test('should create error with correct properties', () {
      final error = AuthError(
        code: 'TEST_ERROR',
        message: 'Test error message',
        details: {'detail': 'test'},
      );

      expect(error.code, 'TEST_ERROR');
      expect(error.message, 'Test error message');
      expect(error.details, {'detail': 'test'});
      expect(error.timestamp, isA<DateTime>());
    });

    test('should create biometricsNotAvailable error correctly', () {
      final error = AuthError.biometricsNotAvailable(
        message: 'Custom message',
        details: {'custom': 'detail'},
      );

      expect(error.code, 'BIOMETRICS_NOT_AVAILABLE');
      expect(error.message, 'Custom message');
      expect(error.details, {'custom': 'detail'});
    });

    test('should create authenticationFailed error correctly', () {
      final error = AuthError.authenticationFailed(
        message: 'Custom message',
        details: {'custom': 'detail'},
      );

      expect(error.code, 'AUTHENTICATION_FAILED');
      expect(error.message, 'Custom message');
      expect(error.details, {'custom': 'detail'});
    });

    test('should create permissionDenied error correctly', () {
      final error = AuthError.permissionDenied(
        message: 'Custom message',
        details: {'custom': 'detail'},
      );

      expect(error.code, 'PERMISSION_DENIED');
      expect(error.message, 'Custom message');
      expect(error.details, {'custom': 'detail'});
    });

    test('should convert to JSON correctly', () {
      final error = AuthError(
        code: 'TEST_ERROR',
        message: 'Test message',
        details: {'test': 'detail'},
      );

      final json = error.toJson();
      expect(json['code'], 'TEST_ERROR');
      expect(json['message'], 'Test message');
      expect(json['details'], {'test': 'detail'});
      expect(json['timestamp'], isA<String>());
    });
  });

  group('BiometricException', () {
    test('should create exception with error', () {
      final error = AuthError(code: 'TEST', message: 'Test');
      final exception = BiometricException(error);

      expect(exception.error, error);
      expect(exception.code, 'TEST');
      expect(exception.message, 'Test');
    });

    test('should create biometricsNotAvailable exception correctly', () {
      final exception = BiometricException.biometricsNotAvailable(
        message: 'Custom message',
        details: {'custom': 'detail'},
      );

      expect(exception.code, 'BIOMETRICS_NOT_AVAILABLE');
      expect(exception.message, 'Custom message');
      expect(exception.details, {'custom': 'detail'});
    });

    test('should create authenticationFailed exception correctly', () {
      final exception = BiometricException.authenticationFailed(
        message: 'Custom message',
        details: {'custom': 'detail'},
      );

      expect(exception.code, 'AUTHENTICATION_FAILED');
      expect(exception.message, 'Custom message');
      expect(exception.details, {'custom': 'detail'});
    });

    test('should create permissionDenied exception correctly', () {
      final exception = BiometricException.permissionDenied(
        message: 'Custom message',
        details: {'custom': 'detail'},
      );

      expect(exception.code, 'PERMISSION_DENIED');
      expect(exception.message, 'Custom message');
      expect(exception.details, {'custom': 'detail'});
    });

    test('should convert to string correctly', () {
      final error = AuthError(code: 'TEST', message: 'Test message');
      final exception = BiometricException(error);

      expect(exception.toString(), 'BiometricException: Test message (TEST)');
    });
  });
}
