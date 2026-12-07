import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/components/application/cubit/application_cubit.dart';
import 'package:cabo/components/settings/cubit/account_deletion_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AccountActions extends StatelessWidget {
  const AccountActions({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDeleting = context.select(
      (AccountDeletionCubit cubit) => cubit.state.isDeleting,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OutlinedButton.icon(
          onPressed: isDeleting
              ? null
              : () => context.read<ApplicationCubit>().signOut(),
          icon: Icon(Icons.logout, color: CaboTheme.m3Primary),
          label: Text(context.l10n.accountCardSignOut),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: isDeleting
              ? null
              : () => context.read<AccountDeletionCubit>().deleteAccount(),
          style: TextButton.styleFrom(foregroundColor: CaboTheme.m3Error),
          icon: isDeleting
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(Icons.delete_forever_rounded, color: CaboTheme.m3Error),
          label: Text(context.l10n.accountCardDeleteAccount),
        ),
      ],
    );
  }
}
