import 'package:equatable/equatable.dart';

enum AuthError {
  // Client side validation only, never returned by Firebase.
  passwordMismatch,
  emailRequired,
  passwordRequired,
  invalidCredentials,
  emailAlreadyInUse,
  credentialAlreadyInUse,
  providerAlreadyLinked,
  weakPassword,
  invalidEmail,
  tooManyRequests,
  network,
  requiresRecentLogin,
  cancelled,
  // The device has no Apple Account, so Sign in with Apple cannot start.
  appleAccountMissing,
  unknown;

  static AuthError fromAuthCode(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return AuthError.invalidCredentials;
      case 'email-already-in-use':
        return AuthError.emailAlreadyInUse;
      case 'credential-already-in-use':
        return AuthError.credentialAlreadyInUse;
      case 'provider-already-linked':
        return AuthError.providerAlreadyLinked;
      case 'weak-password':
        return AuthError.weakPassword;
      case 'invalid-email':
        return AuthError.invalidEmail;
      case 'too-many-requests':
        return AuthError.tooManyRequests;
      case 'network-request-failed':
        return AuthError.network;
      case 'requires-recent-login':
        return AuthError.requiresRecentLogin;
      default:
        return AuthError.unknown;
    }
  }

  static AuthError fromFunctionCode(String code) {
    switch (code) {
      case 'resource-exhausted':
        return AuthError.tooManyRequests;
      case 'invalid-argument':
        return AuthError.invalidEmail;
      case 'unauthenticated':
        return AuthError.invalidCredentials;
      case 'unavailable':
      case 'deadline-exceeded':
        return AuthError.network;
      default:
        return AuthError.unknown;
    }
  }
}

class AuthOutcome extends Equatable {
  const AuthOutcome.success() : error = null;

  const AuthOutcome.failure(this.error);

  final AuthError? error;

  bool get isSuccess => error == null;

  @override
  List<Object?> get props => <Object?>[error];
}
