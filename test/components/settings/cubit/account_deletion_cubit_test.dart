import 'package:bloc_test/bloc_test.dart';
import 'package:cabo/components/settings/account_dialog_service.dart';
import 'package:cabo/components/settings/cubit/account_deletion_cubit.dart';
import 'package:cabo/domain/application/auth_service.dart';
import 'package:cabo/domain/game/public_game_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'account_deletion_cubit_test.mocks.dart';

@GenerateNiceMocks(<MockSpec<dynamic>>[
  MockSpec<AuthService>(),
  MockSpec<PublicGameService>(),
  MockSpec<AccountDialogService>(),
  MockSpec<User>(),
])
void main() {
  const String uid = 'account-uid';

  late MockAuthService authService;
  late MockPublicGameService publicGameService;
  late MockAccountDialogService dialogService;

  setUp(() {
    authService = MockAuthService();
    publicGameService = MockPublicGameService();
    dialogService = MockAccountDialogService();

    final MockUser user = MockUser();
    when(user.uid).thenReturn(uid);
    when(authService.currentUser).thenReturn(user);
    when(dialogService.confirmAccountDeletion()).thenAnswer((_) async => true);
    when(
      authService.checkRecentSignIn(),
    ).thenAnswer((_) async => const AuthOutcome.success());
    when(publicGameService.deleteGamesOwnedBy(uid)).thenAnswer((_) async {});
    when(
      authService.deleteAccount(),
    ).thenAnswer((_) async => const AuthOutcome.success());
    when(
      authService.ensureSignedIn(),
    ).thenAnswer((_) async => const AuthOutcome.success());
  });

  AccountDeletionCubit buildCubit() => AccountDeletionCubit(
    authService: authService,
    publicGameService: publicGameService,
    dialogService: dialogService,
  );

  group('AccountDeletionCubit.deleteAccount', () {
    blocTest<AccountDeletionCubit, AccountDeletionState>(
      'deletes the games before the account and returns to anonymous',
      build: buildCubit,
      act: (AccountDeletionCubit cubit) => cubit.deleteAccount(),
      expect: () => const <AccountDeletionState>[
        AccountDeletionState(status: AccountDeletionStatus.deleting),
        AccountDeletionState(status: AccountDeletionStatus.deleted),
      ],
      verify: (_) {
        verifyInOrder(<Object?>[
          publicGameService.deleteGamesOwnedBy(uid),
          authService.deleteAccount(),
          authService.ensureSignedIn(),
        ]);
      },
    );

    blocTest<AccountDeletionCubit, AccountDeletionState>(
      'deletes nothing when the dialog is cancelled',
      setUp: () => when(
        dialogService.confirmAccountDeletion(),
      ).thenAnswer((_) async => false),
      build: buildCubit,
      act: (AccountDeletionCubit cubit) => cubit.deleteAccount(),
      expect: () => const <AccountDeletionState>[],
      verify: (_) {
        verifyNever(publicGameService.deleteGamesOwnedBy(any));
        verifyNever(authService.deleteAccount());
      },
    );

    blocTest<AccountDeletionCubit, AccountDeletionState>(
      'signs out without deleting anything when a fresh sign-in is needed',
      setUp: () => when(authService.checkRecentSignIn()).thenAnswer(
        (_) async => const AuthOutcome.failure(AuthError.requiresRecentLogin),
      ),
      build: buildCubit,
      act: (AccountDeletionCubit cubit) => cubit.deleteAccount(),
      expect: () => const <AccountDeletionState>[
        AccountDeletionState(status: AccountDeletionStatus.deleting),
        AccountDeletionState(status: AccountDeletionStatus.requiresRecentLogin),
      ],
      verify: (_) {
        verifyNever(publicGameService.deleteGamesOwnedBy(any));
        verifyNever(authService.deleteAccount());
        verifyInOrder(<Object?>[
          authService.signOut(),
          authService.ensureSignedIn(),
        ]);
      },
    );

    blocTest<AccountDeletionCubit, AccountDeletionState>(
      'returns to idle without deleting when the Apple prompt is closed',
      setUp: () => when(
        authService.checkRecentSignIn(),
      ).thenAnswer((_) async => const AuthOutcome.failure(AuthError.cancelled)),
      build: buildCubit,
      act: (AccountDeletionCubit cubit) => cubit.deleteAccount(),
      expect: () => const <AccountDeletionState>[
        AccountDeletionState(status: AccountDeletionStatus.deleting),
        AccountDeletionState(),
      ],
      verify: (_) {
        verifyNever(publicGameService.deleteGamesOwnedBy(any));
        verifyNever(authService.signOut());
      },
    );

    blocTest<AccountDeletionCubit, AccountDeletionState>(
      'keeps the account when deleting the games fails offline',
      setUp: () => when(
        publicGameService.deleteGamesOwnedBy(uid),
      ).thenThrow(FirebaseException(plugin: 'firestore', code: 'unavailable')),
      build: buildCubit,
      act: (AccountDeletionCubit cubit) => cubit.deleteAccount(),
      expect: () => const <AccountDeletionState>[
        AccountDeletionState(status: AccountDeletionStatus.deleting),
        AccountDeletionState(status: AccountDeletionStatus.noConnection),
      ],
      verify: (_) => verifyNever(authService.deleteAccount()),
    );
  });
}
