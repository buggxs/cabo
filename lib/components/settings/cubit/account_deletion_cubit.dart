import 'package:bloc/bloc.dart';
import 'package:cabo/components/settings/account_dialog_service.dart';
import 'package:cabo/domain/application/auth_service.dart';
import 'package:cabo/domain/game/public_game_service.dart';
import 'package:cabo/misc/utils/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

part 'account_deletion_state.dart';

/// Deletes the signed in account: first all games it published, then the
/// account itself. The account is only touched once its games are gone.
class AccountDeletionCubit extends Cubit<AccountDeletionState>
    with LoggerMixin {
  AccountDeletionCubit({
    required AuthService authService,
    required PublicGameService publicGameService,
    required AccountDialogService dialogService,
  }) : _authService = authService,
       _publicGameService = publicGameService,
       _dialogService = dialogService,
       super(const AccountDeletionState());

  static const String _offlineErrorCode = 'unavailable';

  final AuthService _authService;
  final PublicGameService _publicGameService;
  final AccountDialogService _dialogService;

  // The settings screen can be left while a deletion is still running.
  void _emitStatus(AccountDeletionStatus status) {
    if (isClosed) return;
    emit(AccountDeletionState(status: status));
  }

  Future<void> deleteAccount() async {
    final String? uid = _authService.currentUser?.uid;
    if (uid == null || state.isDeleting) {
      return;
    }
    final bool isConfirmed = await _dialogService.confirmAccountDeletion();
    if (!isConfirmed) {
      return;
    }
    _emitStatus(AccountDeletionStatus.deleting);

    final AuthOutcome signInCheck = await _authService.checkRecentSignIn();
    if (!signInCheck.isSuccess) {
      await _handleAuthFailure(signInCheck.error);
      return;
    }
    final bool hasDeletedGames = await _deleteGames(uid);
    if (!hasDeletedGames) {
      return;
    }
    final AuthOutcome deletion = await _authService.deleteAccount();
    if (!deletion.isSuccess) {
      await _handleAuthFailure(deletion.error);
      return;
    }
    await _authService.ensureSignedIn();
    _emitStatus(AccountDeletionStatus.deleted);
  }

  Future<bool> _deleteGames(String uid) async {
    try {
      await _publicGameService.deleteGamesOwnedBy(uid);
      return true;
    } on FirebaseException catch (e) {
      logger.warning('Could not delete the games of the account: ${e.code}');
      _emitStatus(
        e.code == _offlineErrorCode
            ? AccountDeletionStatus.noConnection
            : AccountDeletionStatus.failed,
      );
      return false;
    } on Object catch (e, stackTrace) {
      logger.severe('Unexpected error deleting the games', e, stackTrace);
      _emitStatus(AccountDeletionStatus.failed);
      return false;
    }
  }

  Future<void> _handleAuthFailure(AuthError? error) async {
    switch (error) {
      case AuthError.requiresRecentLogin:
        await _authService.signOut();
        await _authService.ensureSignedIn();
        _emitStatus(AccountDeletionStatus.requiresRecentLogin);
      // The user closed the Apple confirmation: nothing was deleted.
      case AuthError.cancelled:
        _emitStatus(AccountDeletionStatus.idle);
      case AuthError.network:
        _emitStatus(AccountDeletionStatus.noConnection);
      default:
        _emitStatus(AccountDeletionStatus.failed);
    }
  }
}
