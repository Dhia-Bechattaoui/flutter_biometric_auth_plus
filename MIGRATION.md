# Migration Guide: From local_auth to flutter_biometric_auth_plus

This guide helps you migrate from the `local_auth` package to `flutter_biometric_auth_plus` v0.0.2.

## 🚀 **Why Migrate?**

- ✅ **Full platform support**: All 6 platforms (was limited to 4/6)
- ✅ **WASM compatibility**: Web platform fully supported
- ✅ **No external dependencies**: Custom implementation
- ✅ **Better error handling**: Enhanced error messages
- ✅ **Automatic fallback**: Seamless platform switching
- ✅ **Perfect quality score**: 160/160 points in Pana analysis

## 📦 **Dependency Changes**

### Before (local_auth)
```yaml
dependencies:
  local_auth: ^2.0.0
  local_auth_android: ^1.0.0
```

### After (flutter_biometric_auth_plus)
```yaml
dependencies:
  flutter_biometric_auth_plus: ^0.0.2
```

## 🔄 **API Migration**

### 1. Import Changes

#### Before
```dart
import 'package:local_auth/local_auth.dart';
```

#### After
```dart
import 'package:flutter_biometric_auth_plus/flutter_biometric_auth_plus.dart';
```

### 2. Class Instantiation

#### Before
```dart
final LocalAuthentication auth = LocalAuthentication();
```

#### After
```dart
// No instantiation needed - all methods are static
// Use BiometricAuth directly
```

### 3. Check Biometric Availability

#### Before
```dart
final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
final bool canAuthenticate = await auth.isDeviceSupported();
```

#### After
```dart
final bool canAuthenticate = await BiometricAuth.isBiometricsAvailable();
final bool isSupported = await BiometricAuth.isDeviceSupported();
```

### 4. Get Available Biometrics

#### Before
```dart
final List<BiometricType> biometrics = await auth.getAvailableBiometrics();
```

#### After
```dart
final List<BiometricAuthType> biometrics = await BiometricAuth.getAvailableBiometrics();
```

### 5. Basic Authentication

#### Before
```dart
final bool didAuthenticate = await auth.authenticate(
  localizedReason: 'Please authenticate',
  options: const AuthenticationOptions(
    biometricOnly: true,
    stickyAuth: false,
  ),
);
```

#### After
```dart
final AuthResult result = await BiometricAuth.authenticate(
  reason: 'Please authenticate',
);
```

### 6. Authentication with Fallback

#### Before
```dart
final bool didAuthenticate = await auth.authenticate(
  localizedReason: 'Please authenticate',
  options: const AuthenticationOptions(
    biometricOnly: false, // Allows passcode fallback
    stickyAuth: false,
  ),
);
```

#### After
```dart
final AuthResult result = await BiometricAuth.authenticateWithFallback(
  reason: 'Please authenticate',
);
```

## 🔧 **Type Mapping**

| local_auth | flutter_biometric_auth_plus |
|------------|------------------------------|
| `BiometricType.fingerprint` | `BiometricAuthType.fingerprint` |
| `BiometricType.face` | `BiometricAuthType.face` |
| `BiometricType.iris` | `BiometricAuthType.iris` |
| `BiometricType.none` | `BiometricAuthType.none` |

## 📱 **Platform-Specific Changes**

### Android

#### Before
```xml
<!-- local_auth automatically handled permissions -->
```

#### After
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
<uses-permission android:name="android.permission.USE_FINGERPRINT" />
```

### iOS

#### Before
```xml
<!-- local_auth automatically handled permissions -->
```

#### After
```xml
<key>NSFaceIDUsageDescription</key>
<string>This app uses Face ID for secure authentication.</string>
```

## 🎯 **Complete Migration Example**

### Before (local_auth)
```dart
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> checkBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = await _auth.isDeviceSupported();
      return canAuthenticateWithBiometrics || canAuthenticate;
    } catch (e) {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: false,
        ),
      );
    } catch (e) {
      return false;
    }
  }

  Future<bool> authenticateWithFallback(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: false,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
```

### After (flutter_biometric_auth_plus)
```dart
import 'package:flutter_biometric_auth_plus/flutter_biometric_auth_plus.dart';

class BiometricService {
  Future<bool> checkBiometrics() async {
    try {
      return await BiometricAuth.isBiometricsAvailable();
    } catch (e) {
      return false;
    }
  }

  Future<List<BiometricAuthType>> getAvailableBiometrics() async {
    try {
      return await BiometricAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  Future<bool> authenticate(String reason) async {
    try {
      final result = await BiometricAuth.authenticate(reason: reason);
      return result.isSuccess;
    } catch (e) {
      return false;
    }
  }

  Future<bool> authenticateWithFallback(String reason) async {
    try {
      final result = await BiometricAuth.authenticateWithFallback(reason: reason);
      return result.isSuccess;
    } catch (e) {
      return false;
    }
  }
}
```

## 🚨 **Error Handling Changes**

### Before (local_auth)
```dart
try {
  await auth.authenticate(localizedReason: 'Authenticate');
} catch (e) {
  if (e is PlatformException) {
    switch (e.code) {
      case 'NotAvailable':
        print('Biometrics not available');
        break;
      case 'NotEnrolled':
        print('No biometrics enrolled');
        break;
      case 'PasscodeNotSet':
        print('Passcode not set');
        break;
    }
  }
}
```

### After (flutter_biometric_auth_plus)
```dart
try {
  final result = await BiometricAuth.authenticate(reason: 'Authenticate');
  if (result.isSuccess) {
    print('Authentication successful');
  } else {
    print('Authentication failed: ${result.data?['reason']}');
  }
} on BiometricException catch (e) {
  switch (e.code) {
    case 'BIOMETRICS_NOT_AVAILABLE':
      print('Biometrics not available: ${e.message}');
      break;
    case 'AUTHENTICATION_FAILED':
      print('Authentication failed: ${e.message}');
      break;
    case 'PERMISSION_DENIED':
      print('Permission denied: ${e.message}');
      break;
  }
}
```

## 🔍 **Testing Your Migration**

1. **Update dependencies** in `pubspec.yaml`
2. **Update imports** in your Dart files
3. **Replace API calls** using the mapping above
4. **Test on all platforms** to ensure compatibility
5. **Run your test suite** to catch any issues

## 📚 **Additional Resources**

- [API Documentation](https://pub.dev/packages/flutter_biometric_auth_plus)
- [Example App](https://github.com/Dhia-Bechattaoui/flutter_biometric_auth_plus/tree/main/example)
- [Platform Support Guide](README.md#platform-support)
- [Quality Metrics](README.md#quality-metrics)

## 🆘 **Need Help?**

If you encounter issues during migration:

1. Check the [existing issues](https://github.com/Dhia-Bechattaoui/flutter_biometric_auth_plus/issues)
2. Create a new issue with detailed information
3. Review the [example app](https://github.com/Dhia-Bechattaoui/flutter_biometric_auth_plus/tree/main/example)

---

**Happy migrating! 🚀**

*This migration guide covers the most common use cases. For advanced scenarios, refer to the full API documentation.*
