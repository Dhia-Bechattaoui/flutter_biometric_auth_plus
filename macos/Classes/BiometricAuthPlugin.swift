import Flutter
import Cocoa
import LocalAuthentication

public class BiometricAuthPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "biometric_auth_plus", binaryMessenger: registrar.messenger())
    let instance = BiometricAuthPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isBiometricsAvailable":
      let isAvailable = checkBiometricsAvailable()
      result(isAvailable)
      
    case "getAvailableBiometrics":
      let availableBiometrics = getAvailableBiometrics()
      result(availableBiometrics)
      
    case "isDeviceSupported":
      let isSupported = isDeviceSupported()
      result(isSupported)
      
    case "authenticate":
      let args = call.arguments as? [String: Any]
      let reason = args?["reason"] as? String ?? "Please authenticate"
      let preferredType = args?["preferredBiometricType"] as? String
      authenticate(reason: reason, preferredType: preferredType, result: result)
      
    case "authenticateWithPasscode":
      let args = call.arguments as? [String: Any]
      let reason = args?["reason"] as? String ?? "Please enter your passcode"
      authenticateWithPasscode(reason: reason, result: result)
      
    default:
      result(FlutterMethodNotImplemented)
    }
  }
  
  private func checkBiometricsAvailable() -> Bool {
    let context = LAContext()
    var error: NSError?
    
    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
      return true
    }
    
    // Check if device passcode is available as fallback
    if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
      return true
    }
    
    return false
  }
  
  private func getAvailableBiometrics() -> [String] {
    let context = LAContext()
    var error: NSError?
    var availableBiometrics: [String] = []
    
    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
      switch context.biometryType {
      case .touchID:
        availableBiometrics.append("fingerprint")
      case .faceID:
        availableBiometrics.append("face")
      case .none:
        break
      @unknown default:
        break
      }
    }
    
    return availableBiometrics
  }
  
  private func isDeviceSupported() -> Bool {
    let context = LAContext()
    var error: NSError?
    
    return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
  }
  
  private func authenticate(reason: String, preferredType: String?, result: @escaping FlutterResult) {
    let context = LAContext()
    var error: NSError?
    
    // For now, we'll use a simple approach. In a real implementation,
    // you would need to handle the authentication flow properly
    result([
      "success": false,
      "reason": "Authentication not implemented in this demo version",
      "data": [
        "platform": "macOS",
        "message": "This is a placeholder implementation"
      ]
    ])
  }
  
  private func authenticateWithPasscode(reason: String, result: @escaping FlutterResult) {
    let context = LAContext()
    var error: NSError?
    
    // For now, we'll use a simple approach. In a real implementation,
    // you would need to handle the passcode authentication flow properly
    result([
      "success": false,
      "reason": "Passcode authentication not implemented in this demo version",
      "data": [
        "platform": "macOS",
        "message": "This is a placeholder implementation"
      ]
    ])
  }
}
