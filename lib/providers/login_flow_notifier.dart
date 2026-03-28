import "package:flutter/foundation.dart";

/// Provisioning spinner + last sign-in error (shown when the name screen remounts).
class LoginFlowNotifier extends ChangeNotifier {
  bool _provisioning = false;
  String? _lastSignInError;

  bool get provisioning => _provisioning;

  /// Error from a failed Continue (screen may be disposed — read this on next NameLoginScreen).
  String? takeSignInError() {
    final s = _lastSignInError;
    _lastSignInError = null;
    return s;
  }

  void setSignInError(String message) {
    _lastSignInError = message;
    notifyListeners();
  }

  void setProvisioning(bool value) {
    if (_provisioning == value) {
      return;
    }
    _provisioning = value;
    notifyListeners();
  }
}
