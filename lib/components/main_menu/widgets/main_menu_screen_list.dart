import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/common/presentation/widgets/scroll_edge_fade.dart';
import 'package:cabo/components/about/about_screen.dart';
import 'package:cabo/components/game_history/game_history_screen.dart';
import 'package:cabo/components/main_menu/cubit/main_menu_cubit.dart';
import 'package:cabo/components/main_menu/widgets/main_menu_action_card.dart';
import 'package:cabo/components/main_menu/widgets/main_menu_header.dart';
import 'package:cabo/components/main_menu/widgets/main_menu_utility_tile.dart';
import 'package:cabo/components/main_menu/widgets/running_game_tab.dart';
import 'package:cabo/components/rule_set/rule_set_screen.dart';
import 'package:cabo/components/settings/settings_screen.dart';
import 'package:cabo/domain/game/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const double _tileSpacing = 16;

class MainMenuScreenList extends StatelessWidget {
  const MainMenuScreenList({super.key});

  @override
  Widget build(BuildContext context) {
    final MainMenuCubit cubit = context.watch<MainMenuCubit>();
    final Widget? runningGameTab = _buildRunningGameTab(cubit);

    return SafeArea(
      child: ScrollEdgeFade(
        axis: Axis.vertical,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 576),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const MainMenuHeader(),
                    const SizedBox(height: 32),
                    _buildStartCard(context, cubit, runningGameTab != null),
                    ?runningGameTab,
                    const SizedBox(height: 16),
                    MainMenuActionCard(
                      icon: Icons.group_add,
                      title: context.l10n.menuEntryJoinGame,
                      description: context.l10n.mainMenuJoinBoardDescription,
                      backgroundColor: CaboTheme.m3Secondary,
                      foregroundColor: CaboTheme.onSecondary,
                      titleColor: CaboTheme.secondaryContainer,
                      accentColor: CaboTheme.onSecondaryFixedVariant,
                      onTap: () => cubit.showJoinGameDialog(),
                    ),
                    const SizedBox(height: 24),
                    ..._buildUtilityTiles(context, cubit),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStartCard(
    BuildContext context,
    MainMenuCubit cubit,
    bool hasRunningGameTab,
  ) {
    final Widget card = MainMenuActionCard(
      icon: Icons.add_circle,
      title: context.l10n.menuEntryTrackStats,
      description: context.l10n.mainMenuStartBoardDescription,
      backgroundColor: CaboTheme.primaryContainer,
      foregroundColor: CaboTheme.onPrimaryContainer,
      accentColor: CaboTheme.m3Primary,
      decorationAsset: 'assets/images/background_button_icon.svg',
      onTap: () => cubit.showChoosePlayerScreen(),
    );
    if (!hasRunningGameTab) {
      return card;
    }
    // The tab's side edges continue behind the rounded bottom corners of the
    // card, so both join without a gap while the card stays in front.
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: CaboTheme.cardRadius,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: RunningGameTab.borderSide,
                  right: RunningGameTab.borderSide,
                ),
              ),
            ),
          ),
        ),
        card,
      ],
    );
  }

  Widget? _buildRunningGameTab(MainMenuCubit cubit) {
    final MainMenuState state = cubit.state;
    final Game? runningGame = state is MainMenu ? state.runningGame : null;
    if (runningGame == null) {
      return null;
    }
    return RunningGameTab(
      game: runningGame,
      onTap: () => cubit.continueRunningGame(),
    );
  }

  List<Widget> _buildUtilityTiles(BuildContext context, MainMenuCubit cubit) {
    return <Widget>[
      _UtilityTileRow(
        leading: MainMenuUtilityTile(
          icon: Icons.menu_book,
          label: context.l10n.menuEntryGameRules,
          onTap: () => cubit.pushToScreen(RuleSetScreen.route),
        ),
        trailing: MainMenuUtilityTile(
          icon: Icons.history,
          label: context.l10n.menuEntryGameHistory,
          onTap: () => cubit.pushToScreen(GameHistoryScreen.route),
        ),
      ),
      const SizedBox(height: _tileSpacing),
      _UtilityTileRow(
        leading: MainMenuUtilityTile(
          icon: Icons.info_outline,
          label: context.l10n.menuEntryGameAboutScreen,
          onTap: () => cubit.pushToScreen(AboutScreen.route),
        ),
        trailing: MainMenuUtilityTile(
          icon: Icons.settings,
          label: context.l10n.menuEntrySettings,
          onTap: () => cubit.pushToScreen(SettingsScreen.route),
        ),
      ),
    ];
  }
}

// Two tiles side by side with equal height, so a label wrapping into a second
// line never leaves its neighbour shorter.
class _UtilityTileRow extends StatelessWidget {
  const _UtilityTileRow({required this.leading, required this.trailing});

  final Widget leading;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: leading),
          const SizedBox(width: _tileSpacing),
          Expanded(child: trailing),
        ],
      ),
    );
  }
}
