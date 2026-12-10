import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/components/settings/cubit/account_deletion_cubit.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reports the outcome of an account deletion as a snack bar.
class AccountDeletionListener extends StatelessWidget {
  const AccountDeletionListener({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AccountDeletionCubit, AccountDeletionState>(
      listener: (BuildContext context, AccountDeletionState state) {
        final String? message = _messageFor(state.status, context.l10n);
        if (message == null) {
          return;
        }
        final bool isSuccess = state.status == AccountDeletionStatus.deleted;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isSuccess
                ? CaboTheme.m3Secondary
                : CaboTheme.m3Error,
          ),
        );
      },
      child: child,
    );
  }

  String? _messageFor(AccountDeletionStatus status, AppLocalizations l10n) {
    switch (status) {
      case AccountDeletionStatus.idle:
      case AccountDeletionStatus.deleting:
        return null;
      case AccountDeletionStatus.deleted:
        return l10n.deleteAccountSuccess;
      case AccountDeletionStatus.requiresRecentLogin:
        return l10n.deleteAccountRequiresRecentLogin;
      case AccountDeletionStatus.noConnection:
        return l10n.deleteAccountNoConnection;
      case AccountDeletionStatus.failed:
        return l10n.deleteAccountFailed;
    }
  }
}
