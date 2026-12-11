import 'package:firebase_auth/firebase_auth.dart';

const Set<String> _cancellationCodes = <String>{
  'canceled',
  'web-context-canceled',
};

// Without an Apple Account on the device, ASAuthorizationController fails
// with ASAuthorizationError.unknown (1000) once the system dialog is closed.
// firebase_auth reports it as the generic code 'unknown' and only keeps the
// native domain and code in the message.
final RegExp _missingAppleAccountPattern = RegExp(
  r'Domain=com\.apple\.AuthenticationServices\.AuthorizationError Code=1000\b',
);

extension AppleAuthErrors on FirebaseAuthException {
  bool get isCancellation => _cancellationCodes.contains(code);

  bool get isMissingAppleAccount =>
      code == 'unknown' && _missingAppleAccountPattern.hasMatch(message ?? '');
}
