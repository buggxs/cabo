import 'package:cabo/domain/application/auth_service.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'auth_service_test.mocks.dart';

// Renamed to avoid clashing with firebase_auth_mocks' MockFirebaseAuth/MockUser.
@GenerateNiceMocks(<MockSpec<dynamic>>[
  MockSpec<FirebaseAuth>(as: #MockitoFirebaseAuth),
  MockSpec<User>(as: #MockitoUser),
  MockSpec<UserCredential>(as: #MockitoUserCredential),
  MockSpec<IdTokenResult>(),
  MockSpec<UserInfo>(),
  MockSpec<AdditionalUserInfo>(),
  MockSpec<GoogleSignIn>(),
  MockSpec<GoogleSignInAccount>(),
  MockSpec<GoogleSignInAuthorizationClient>(),
  MockSpec<FirebaseFunctions>(),
  MockSpec<HttpsCallable>(),
  MockSpec<HttpsCallableResult<void>>(as: #MockCallableResult),
])
void main() {
  group('AuthService.ensureSignedIn', () {
    test('signs in anonymously when nobody is signed in', () async {
      final MockFirebaseAuth auth = MockFirebaseAuth();
      final AuthService service = AuthService(auth: auth);

      final AuthOutcome outcome = await service.ensureSignedIn();

      expect(outcome.isSuccess, isTrue);
      expect(auth.currentUser, isNotNull);
      expect(auth.currentUser!.isAnonymous, isTrue);
    });

    test('is idempotent and keeps the existing user', () async {
      final MockUser existing = MockUser(uid: 'existing-uid');
      final MockFirebaseAuth auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: existing,
      );
      final AuthService service = AuthService(auth: auth);

      final AuthOutcome outcome = await service.ensureSignedIn();

      expect(outcome.isSuccess, isTrue);
      expect(auth.currentUser!.uid, 'existing-uid');
    });

    test('reports a network failure without throwing', () async {
      final MockFirebaseAuth auth = MockFirebaseAuth();
      whenCalling(Invocation.method(#signInAnonymously, null))
          .on(auth)
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      final AuthService service = AuthService(auth: auth);

      final AuthOutcome outcome = await service.ensureSignedIn();

      expect(outcome.isSuccess, isFalse);
      expect(outcome.error, AuthError.network);
    });
  });

  group('AuthService.registerWithEmail', () {
    // Mockito instead of MockUser: firebase_auth_mocks cannot link an
    // anonymous user at all -- MockUser.linkWithCredential builds a
    // MockUserCredential(false) and asserts isAnonymous matches, which always
    // trips for an anonymous user.
    late MockitoFirebaseAuth auth;
    late MockitoUser user;
    late AuthService service;

    setUp(() {
      auth = MockitoFirebaseAuth();
      user = MockitoUser();
      service = AuthService(auth: auth);
      when(auth.currentUser).thenReturn(user);
      when(
        user.linkWithCredential(any),
      ).thenAnswer((_) async => MockitoUserCredential());
    });

    test('links onto the anonymous user and keeps the uid', () async {
      when(user.isAnonymous).thenReturn(true);
      when(user.uid).thenReturn('anonymous-uid');

      final AuthOutcome outcome = await service.registerWithEmail(
        email: 'player@example.com',
        password: 'sup3rSecret',
      );

      expect(outcome.isSuccess, isTrue);
      verify(user.linkWithCredential(any)).called(1);
      verifyNever(
        auth.createUserWithEmailAndPassword(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ),
      );
      expect(auth.currentUser!.uid, 'anonymous-uid');
    });

    test('creates a fresh account when nobody is signed in', () async {
      when(auth.currentUser).thenReturn(null);
      when(
        auth.createUserWithEmailAndPassword(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ),
      ).thenAnswer((_) async => MockitoUserCredential());

      final AuthOutcome outcome = await service.registerWithEmail(
        email: 'player@example.com',
        password: 'sup3rSecret',
      );

      // Creating the account is the whole contract now: sending the mail is a
      // separate step, so a failing mail no longer masks a created account.
      expect(outcome.isSuccess, isTrue);
      verify(
        auth.createUserWithEmailAndPassword(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ),
      ).called(1);
      verifyNever(user.linkWithCredential(any));
    });

    test('reports emailAlreadyInUse instead of switching the uid', () async {
      when(user.isAnonymous).thenReturn(true);
      when(user.uid).thenReturn('anonymous-uid');
      when(
        user.linkWithCredential(any),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      final AuthOutcome outcome = await service.registerWithEmail(
        email: 'taken@example.com',
        password: 'sup3rSecret',
      );

      expect(outcome.error, AuthError.emailAlreadyInUse);
      verifyNever(
        auth.signInWithEmailAndPassword(
          email: anyNamed('email'),
          password: anyNamed('password'),
        ),
      );
      expect(auth.currentUser!.uid, 'anonymous-uid');
    });

    test('maps a weak password to a field level error', () async {
      when(user.isAnonymous).thenReturn(true);
      when(
        user.linkWithCredential(any),
      ).thenThrow(FirebaseAuthException(code: 'weak-password'));

      final AuthOutcome outcome = await service.registerWithEmail(
        email: 'player@example.com',
        password: '123',
      );

      expect(outcome.error, AuthError.weakPassword);
    });
  });

  group('AuthService.signInWithGoogle', () {
    late MockitoFirebaseAuth auth;
    late MockitoUser anonymous;
    late MockGoogleSignIn googleSignIn;
    late AuthService service;

    setUp(() {
      auth = MockitoFirebaseAuth();
      anonymous = MockitoUser();
      googleSignIn = MockGoogleSignIn();
      service = AuthService(auth: auth, googleSignIn: googleSignIn);
      when(auth.currentUser).thenReturn(anonymous);
      when(anonymous.isAnonymous).thenReturn(true);
    });

    test('falls back to signing in when the account already exists', () async {
      // Everybody is anonymous now, so linking is the normal path -- and it
      // fails for anyone who already owns this Google account. Without the
      // fallback those users could never sign in again.
      when(
        anonymous.linkWithCredential(any),
      ).thenThrow(FirebaseAuthException(code: 'credential-already-in-use'));
      when(
        auth.signInWithCredential(any),
      ).thenAnswer((_) async => MockitoUserCredential());

      final AuthOutcome outcome = await service.linkOrSignInForTest(
        EmailAuthProvider.credential(
          email: 'player@example.com',
          password: 'sup3rSecret',
        ),
      );

      expect(outcome.isSuccess, isTrue);
      verify(auth.signInWithCredential(any)).called(1);
    });

    test('keeps the uid when linking works', () async {
      when(
        anonymous.linkWithCredential(any),
      ).thenAnswer((_) async => MockitoUserCredential());

      final AuthOutcome outcome = await service.linkOrSignInForTest(
        EmailAuthProvider.credential(
          email: 'player@example.com',
          password: 'sup3rSecret',
        ),
      );

      expect(outcome.isSuccess, isTrue);
      verify(anonymous.linkWithCredential(any)).called(1);
      verifyNever(auth.signInWithCredential(any));
    });

    test('returns a failure when linking throws instead of escaping', () async {
      final MockGoogleSignInAccount account = MockGoogleSignInAccount();
      final MockGoogleSignInAuthorizationClient authorizationClient =
          MockGoogleSignInAuthorizationClient();
      when(googleSignIn.initialize()).thenAnswer((_) async {});
      when(
        googleSignIn.authenticate(scopeHint: anyNamed('scopeHint')),
      ).thenAnswer((_) async => account);
      when(
        account.authentication,
      ).thenReturn(const GoogleSignInAuthentication(idToken: 'id-token'));
      when(googleSignIn.authorizationClient).thenReturn(authorizationClient);
      when(authorizationClient.authorizationForScopes(any)).thenAnswer(
        (_) async =>
            const GoogleSignInClientAuthorization(accessToken: 'access-token'),
      );
      when(
        anonymous.linkWithCredential(any),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      final AuthOutcome outcome = await service.signInWithGoogle();

      expect(outcome.error, AuthError.network);
    });

    test('rethrows an unrelated failure instead of signing in', () async {
      when(
        anonymous.linkWithCredential(any),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      await expectLater(
        service.linkOrSignInForTest(
          EmailAuthProvider.credential(
            email: 'player@example.com',
            password: 'sup3rSecret',
          ),
        ),
        throwsA(isA<FirebaseAuthException>()),
      );
      verifyNever(auth.signInWithCredential(any));
    });
  });

  group('AuthService.signInWithApple', () {
    late MockitoFirebaseAuth auth;
    late MockitoUser anonymous;
    late AuthService service;

    setUp(() {
      auth = MockitoFirebaseAuth();
      anonymous = MockitoUser();
      service = AuthService(auth: auth);
      when(auth.currentUser).thenReturn(anonymous);
      when(anonymous.isAnonymous).thenReturn(true);
    });

    test('links onto the anonymous user instead of replacing it', () async {
      when(
        anonymous.linkWithProvider(any),
      ).thenAnswer((_) async => MockitoUserCredential());

      final AuthOutcome outcome = await service.signInWithApple();

      expect(outcome.isSuccess, isTrue);
      verify(anonymous.linkWithProvider(any)).called(1);
      verifyNever(auth.signInWithProvider(any));
    });

    test('reports a closed Apple sheet as cancelled', () async {
      when(
        anonymous.linkWithProvider(any),
      ).thenThrow(FirebaseAuthException(code: 'canceled'));

      final AuthOutcome outcome = await service.signInWithApple();

      expect(outcome.error, AuthError.cancelled);
    });

    test('reports a missing Apple Account instead of a failure', () async {
      // Message format of firebase_auth for ASAuthorizationError.unknown.
      when(anonymous.linkWithProvider(any)).thenThrow(
        FirebaseAuthException(
          code: 'unknown',
          message:
              'The operation couldn’t be completed. '
              '(Domain=com.apple.AuthenticationServices.AuthorizationError '
              'Code=1000)',
        ),
      );

      final AuthOutcome outcome = await service.signInWithApple();

      expect(outcome.error, AuthError.appleAccountMissing);
    });

    test('keeps other unknown errors as failures', () async {
      when(anonymous.linkWithProvider(any)).thenThrow(
        FirebaseAuthException(
          code: 'unknown',
          message:
              'An internal error has occurred. '
              '(Domain=FIRAuthErrorDomain Code=17999)',
        ),
      );

      final AuthOutcome outcome = await service.signInWithApple();

      expect(outcome.error, AuthError.unknown);
    });

    test('signs in with the returned credential on a conflict', () async {
      // The Apple sheet must not open a second time: Firebase hands back the
      // credential of the existing account with the error.
      final AuthCredential existing = AuthCredential(
        providerId: 'apple.com',
        signInMethod: 'apple.com',
        token: 1,
      );
      when(anonymous.linkWithProvider(any)).thenThrow(
        FirebaseAuthException(
          code: 'credential-already-in-use',
          credential: existing,
        ),
      );
      when(
        auth.signInWithCredential(existing),
      ).thenAnswer((_) async => MockitoUserCredential());

      final AuthOutcome outcome = await service.signInWithApple();

      expect(outcome.isSuccess, isTrue);
      verify(auth.signInWithCredential(existing)).called(1);
      verifyNever(auth.signInWithProvider(any));
    });
  });

  group('AuthService.signInWithEmail', () {
    test('maps wrong credentials to invalidCredentials', () async {
      final MockFirebaseAuth auth = MockFirebaseAuth();
      whenCalling(
        Invocation.method(#signInWithEmailAndPassword, null),
      ).on(auth).thenThrow(FirebaseAuthException(code: 'wrong-password'));
      final AuthService service = AuthService(auth: auth);

      final AuthOutcome outcome = await service.signInWithEmail(
        email: 'player@example.com',
        password: 'nope',
      );

      expect(outcome.error, AuthError.invalidCredentials);
    });
  });

  group('AuthService mail functions', () {
    late MockitoFirebaseAuth auth;
    late MockitoUser user;
    late MockFirebaseFunctions functions;
    late MockHttpsCallable callable;
    late AuthService service;

    setUp(() {
      auth = MockitoFirebaseAuth();
      user = MockitoUser();
      functions = MockFirebaseFunctions();
      callable = MockHttpsCallable();
      service = AuthService(auth: auth, functions: functions);
      when(auth.currentUser).thenReturn(user);
      when(functions.httpsCallable(any)).thenReturn(callable);
    });

    test('sends the verification mail through our own function', () async {
      // Firebase blocks editing this project's templates, so the mail comes
      // from a Cloud Function rather than from sendEmailVerification().
      when(
        callable.call<void>(any),
      ).thenAnswer((_) async => MockCallableResult());

      final AuthOutcome outcome = await service.sendVerificationEmail();

      expect(outcome.isSuccess, isTrue);
      verify(functions.httpsCallable('sendVerificationEmail')).called(1);
      verifyNever(user.sendEmailVerification(any));
    });

    test('reports the throttle as tooManyRequests', () async {
      when(callable.call<void>(any)).thenThrow(
        FirebaseFunctionsException(
          code: 'resource-exhausted',
          message: 'zu schnell',
        ),
      );

      final AuthOutcome outcome = await service.sendVerificationEmail();

      expect(outcome.error, AuthError.tooManyRequests);
    });

    test('reports an offline call as a network error', () async {
      when(callable.call<void>(any)).thenThrow(
        FirebaseFunctionsException(code: 'unavailable', message: 'offline'),
      );

      final AuthOutcome outcome = await service.sendVerificationEmail();

      expect(outcome.error, AuthError.network);
    });

    test('fails without a signed in user instead of calling out', () async {
      when(auth.currentUser).thenReturn(null);

      final AuthOutcome outcome = await service.sendVerificationEmail();

      expect(outcome.isSuccess, isFalse);
      verifyNever(functions.httpsCallable(any));
    });

    test('passes the address on for a password reset', () async {
      when(
        callable.call<void>(any),
      ).thenAnswer((_) async => MockCallableResult());

      final AuthOutcome outcome = await service.sendPasswordResetEmail(
        'player@example.com',
      );

      expect(outcome.isSuccess, isTrue);
      verify(functions.httpsCallable('sendPasswordResetEmail')).called(1);
      verify(
        callable.call<void>(<String, dynamic>{'email': 'player@example.com'}),
      ).called(1);
    });
  });

  group('AuthService.refreshVerificationStatus', () {
    test(
      'forces an ID token refresh so the rules see email_verified',
      () async {
        // Mockito instead of MockUser: emailVerified is final on the fake, and
        // the forced refresh is exactly what needs verifying here.
        final MockitoFirebaseAuth auth = MockitoFirebaseAuth();
        final MockitoUser user = MockitoUser();
        when(auth.currentUser).thenReturn(user);
        when(user.reload()).thenAnswer((_) async {});
        when(user.getIdToken(true)).thenAnswer((_) async => 'fresh-token');
        when(user.emailVerified).thenReturn(true);
        final AuthService service = AuthService(auth: auth);

        final bool isVerified = await service.refreshVerificationStatus();

        expect(isVerified, isTrue);
        verify(user.reload()).called(1);
        verify(user.getIdToken(true)).called(1);
      },
    );

    test('returns false when nobody is signed in', () async {
      final MockitoFirebaseAuth auth = MockitoFirebaseAuth();
      when(auth.currentUser).thenReturn(null);
      final AuthService service = AuthService(auth: auth);

      expect(await service.refreshVerificationStatus(), isFalse);
    });

    test('returns false when the refresh fails', () async {
      final MockitoFirebaseAuth auth = MockitoFirebaseAuth();
      final MockitoUser user = MockitoUser();
      when(auth.currentUser).thenReturn(user);
      when(
        user.reload(),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      final AuthService service = AuthService(auth: auth);

      expect(await service.refreshVerificationStatus(), isFalse);
    });
  });

  group('AuthService account deletion', () {
    late MockitoFirebaseAuth auth;
    late MockitoUser user;
    late AuthService service;

    setUp(() {
      auth = MockitoFirebaseAuth();
      user = MockitoUser();
      service = AuthService(auth: auth);
      when(auth.currentUser).thenReturn(user);
    });

    test('demands a fresh sign-in when the last one is too old', () async {
      final MockIdTokenResult token = MockIdTokenResult();
      when(
        token.authTime,
      ).thenReturn(DateTime.now().subtract(const Duration(minutes: 10)));
      when(user.getIdTokenResult()).thenAnswer((_) async => token);

      final AuthOutcome outcome = await service.checkRecentSignIn();

      expect(outcome.error, AuthError.requiresRecentLogin);
    });

    test('reports requires-recent-login from Firebase as such', () async {
      when(
        user.delete(),
      ).thenThrow(FirebaseAuthException(code: 'requires-recent-login'));

      final AuthOutcome outcome = await service.deleteAccount();

      expect(outcome.error, AuthError.requiresRecentLogin);
    });

    void stubAppleReauthentication() {
      final MockUserInfo appleInfo = MockUserInfo();
      final MockitoUserCredential credential = MockitoUserCredential();
      final MockAdditionalUserInfo additionalInfo = MockAdditionalUserInfo();
      when(appleInfo.providerId).thenReturn('apple.com');
      when(user.providerData).thenReturn(<UserInfo>[appleInfo]);
      when(
        user.reauthenticateWithProvider(any),
      ).thenAnswer((_) async => credential);
      when(credential.additionalUserInfo).thenReturn(additionalInfo);
      when(additionalInfo.authorizationCode).thenReturn('fresh-code');
    }

    test('revokes the Apple token with a fresh code before deleting', () async {
      // Apple accounts confirm again right before the deletion, because only
      // that yields the authorization code needed to revoke the token.
      stubAppleReauthentication();

      final AuthOutcome check = await service.checkRecentSignIn();
      final AuthOutcome deletion = await service.deleteAccount();

      expect(check.isSuccess, isTrue);
      expect(deletion.isSuccess, isTrue);
      verifyInOrder(<dynamic>[
        auth.revokeTokenWithAuthorizationCode('fresh-code'),
        user.delete(),
      ]);
    });

    test(
      'deletes the account even when revoking the Apple token fails',
      () async {
        // Without the Apple key in Firebase the revocation always fails; the
        // account must still be deleted.
        stubAppleReauthentication();
        when(
          auth.revokeTokenWithAuthorizationCode(any),
        ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

        await service.checkRecentSignIn();
        final AuthOutcome deletion = await service.deleteAccount();

        expect(deletion.isSuccess, isTrue);
        verify(user.delete()).called(1);
      },
    );
  });
}
