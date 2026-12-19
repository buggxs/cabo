import 'dart:async';

import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/components/main_menu/cubit/main_menu_cubit.dart';
import 'package:cabo/components/main_menu/widgets/choose_players.dart';
import 'package:cabo/components/main_menu/widgets/main_menu_screen_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  static const String route = 'main_menu_screen';

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MainMenuCubit>(
      create: (_) {
        final MainMenuCubit cubit = MainMenuCubit();
        unawaited(cubit.loadRunningGame());
        return cubit;
      },
      child: const _MainMenuScreenContent(),
    );
  }
}

class _MainMenuScreenContent extends StatelessWidget {
  const _MainMenuScreenContent();

  @override
  Widget build(BuildContext context) {
    final MainMenuCubit cubit = context.watch<MainMenuCubit>();
    final MainMenuState state = cubit.state;

    return PopScope(
      onPopInvokedWithResult: (bool didPop, _) {
        if (didPop) {
          return;
        }
        unawaited(cubit.onWillPop());
      },
      canPop: state is MainMenu,
      child: _buildBody(state),
    );
  }

  Widget _buildBody(MainMenuState state) {
    if (state is ChoosePlayers) {
      return const ChoosePlayersScreen();
    }

    return Scaffold(
      backgroundColor: CaboTheme.scaffoldBackground,
      body: const MainMenuScreenList(),
    );
  }
}
