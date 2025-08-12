#include <flutter/plugin_registrar.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <memory>
#include <string>
#include <vector>

namespace biometric_auth_plus {

class BiometricAuthPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrar* registrar);

  BiometricAuthPlugin();

  virtual ~BiometricAuthPlugin();

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
      
  bool CheckBiometricsAvailable();
  std::vector<std::string> GetAvailableBiometrics();
  bool IsDeviceSupported();
  void Authenticate(const std::string& reason, const std::string& preferredType,
                   std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  void AuthenticateWithPasscode(const std::string& reason,
                               std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

void BiometricAuthPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrar* registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "biometric_auth_plus",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<BiometricAuthPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto& call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

BiometricAuthPlugin::BiometricAuthPlugin() {}

BiometricAuthPlugin::~BiometricAuthPlugin() {}

void BiometricAuthPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (method_call.method_name().compare("isBiometricsAvailable") == 0) {
    bool isAvailable = CheckBiometricsAvailable();
    result->Success(flutter::EncodableValue(isAvailable));
  } else if (method_call.method_name().compare("getAvailableBiometrics") == 0) {
    std::vector<std::string> biometrics = GetAvailableBiometrics();
    std::vector<flutter::EncodableValue> encodable_biometrics;
    for (const auto& biometric : biometrics) {
      encodable_biometrics.push_back(flutter::EncodableValue(biometric));
    }
    result->Success(flutter::EncodableValue(encodable_biometrics));
  } else if (method_call.method_name().compare("isDeviceSupported") == 0) {
    bool isSupported = IsDeviceSupported();
    result->Success(flutter::EncodableValue(isSupported));
  } else if (method_call.method_name().compare("authenticate") == 0) {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    std::string reason = "Please authenticate";
    std::string preferredType = "";
    
    if (arguments) {
      auto reason_it = arguments->find(flutter::EncodableValue("reason"));
      if (reason_it != arguments->end()) {
        reason = std::get<std::string>(reason_it->second);
      }
      auto type_it = arguments->find(flutter::EncodableValue("preferredBiometricType"));
      if (type_it != arguments->end()) {
        preferredType = std::get<std::string>(type_it->second);
      }
    }
    
    Authenticate(reason, preferredType, std::move(result));
  } else if (method_call.method_name().compare("authenticateWithPasscode") == 0) {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    std::string reason = "Please enter your passcode";
    
    if (arguments) {
      auto reason_it = arguments->find(flutter::EncodableValue("reason"));
      if (reason_it != arguments->end()) {
        reason = std::get<std::string>(reason_it->second);
      }
    }
    
    AuthenticateWithPasscode(reason, std::move(result));
  } else {
    result->NotImplemented();
  }
}

bool BiometricAuthPlugin::CheckBiometricsAvailable() {
  // For now, we'll use a simple approach. In a real implementation,
  // you would check for Linux biometric authentication methods like:
  // - PAM modules
  // - fprintd (fingerprint daemon)
  // - libfprint
  // - Other Linux-specific biometric solutions
  return false;
}

std::vector<std::string> BiometricAuthPlugin::GetAvailableBiometrics() {
  // For now, we'll use a simple approach. In a real implementation,
  // you would check available Linux biometric types
  return std::vector<std::string>();
}

bool BiometricAuthPlugin::IsDeviceSupported() {
  // For now, we'll use a simple approach. In a real implementation,
  // you would check Linux biometric support
  return false;
}

void BiometricAuthPlugin::Authenticate(const std::string& reason, const std::string& preferredType,
                                     std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  // For now, we'll use a simple approach. In a real implementation,
  // you would handle Linux biometric authentication
  flutter::EncodableMap response;
  response[flutter::EncodableValue("success")] = flutter::EncodableValue(false);
  response[flutter::EncodableValue("reason")] = flutter::EncodableValue("Authentication not implemented in this demo version");
  
  flutter::EncodableMap data;
  data[flutter::EncodableValue("platform")] = flutter::EncodableValue("Linux");
  data[flutter::EncodableValue("message")] = flutter::EncodableValue("This is a placeholder implementation");
  response[flutter::EncodableValue("data")] = flutter::EncodableValue(data);
  
  result->Success(flutter::EncodableValue(response));
}

void BiometricAuthPlugin::AuthenticateWithPasscode(const std::string& reason,
                                                 std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  // For now, we'll use a simple approach. In a real implementation,
  // you would handle Linux passcode authentication
  flutter::EncodableMap response;
  response[flutter::EncodableValue("success")] = flutter::EncodableValue(false);
  response[flutter::EncodableValue("reason")] = flutter::EncodableValue("Passcode authentication not implemented in this demo version");
  
  flutter::EncodableMap data;
  data[flutter::EncodableValue("platform")] = flutter::EncodableValue("Linux");
  data[flutter::EncodableValue("message")] = flutter::EncodableValue("This is a placeholder implementation");
  response[flutter::EncodableValue("data")] = flutter::EncodableValue(data);
  
  result->Success(flutter::EncodableValue(response));
}

}  // namespace biometric_auth_plus

void BiometricAuthPluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  biometric_auth_plus::BiometricAuthPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrar>(registrar));
}
