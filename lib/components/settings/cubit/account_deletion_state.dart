part of 'account_deletion_cubit.dart';

enum AccountDeletionStatus {
  idle,
  deleting,
  deleted,
  requiresRecentLogin,
  noConnection,
  failed,
}

class AccountDeletionState extends Equatable {
  const AccountDeletionState({this.status = AccountDeletionStatus.idle});

  final AccountDeletionStatus status;

  bool get isDeleting => status == AccountDeletionStatus.deleting;

  @override
  List<Object?> get props => <Object?>[status];
}
