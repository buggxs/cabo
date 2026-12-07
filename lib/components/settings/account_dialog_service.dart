import 'package:cabo/common/presentation/widgets/cabo_choice_dialog.dart';
import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/core/app_navigator/navigation_service.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Dialogs of the account settings, shown through the [NavigationService] so
/// cubits can ask for a confirmation without a [BuildContext].
class AccountDialogService {
  Future<bool> confirmAccountDeletion() async {
    final bool? isConfirmed = await app<NavigationService>()
        .showAppDialog<bool>(
          dialog: (BuildContext context) {
            final AppLocalizations l10n = context.l10n;

            return CaboChoiceDialog(
              icon: Icons.delete_forever_rounded,
              isDestructive: true,
              content: <Widget>[
                Text(
                  l10n.deleteAccountDialogTitle,
                  style: CaboTheme.headlineMediumStyle.copyWith(
                    color: CaboTheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.deleteAccountDialogText,
                  style: CaboTheme.bodyLargeStyle.copyWith(
                    color: CaboTheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              confirmLabel: l10n.deleteAccountDialogConfirm,
              cancelLabel: l10n.dialogCancel,
            );
          },
        );
    return isConfirmed ?? false;
  }
}
