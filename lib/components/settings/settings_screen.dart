import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/components/settings/account_dialog_service.dart';
import 'package:cabo/components/settings/cubit/account_deletion_cubit.dart';
import 'package:cabo/components/settings/widgets/account_card.dart';
import 'package:cabo/components/settings/widgets/account_deletion_listener.dart';
import 'package:cabo/components/settings/widgets/design_selection_card.dart';
import 'package:cabo/core/app_navigator/navigation_service.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:cabo/domain/application/auth_service.dart';
import 'package:cabo/domain/game/public_game_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String route = 'settings_screen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CaboTheme.scaffoldBackground,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: CaboTheme.scaffoldBackground,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: CaboTheme.m3Primary),
          onPressed: () => app<NavigationService>().pop(),
        ),
        title: Text(
          context.l10n.settingsScreenTitle,
          style: CaboTheme.headlineMediumStyle.copyWith(
            color: CaboTheme.m3Primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocProvider<AccountDeletionCubit>(
        create: (_) => AccountDeletionCubit(
          authService: app<AuthService>(),
          publicGameService: app<PublicGameService>(),
          dialogService: app<AccountDialogService>(),
        ),
        child: AccountDeletionListener(
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 576),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: const <Widget>[
                    AccountCard(),
                    SizedBox(height: 16),
                    DesignSelectionCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
