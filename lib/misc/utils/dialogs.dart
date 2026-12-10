import 'package:auto_size_text/auto_size_text.dart';
import 'package:cabo/common/presentation/widgets/cabo_choice_dialog.dart';
import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/components/statistics/widgets/points_entry_sheet.dart';
import 'package:cabo/components/statistics/widgets/round_closer_sheet.dart';
import 'package:cabo/core/app_navigator/navigation_service.dart';
import 'package:cabo/domain/application/auth_service.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:cabo/domain/game/game.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:cabo/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';

class StatisticsDialogService {
  Future<Map<String, int?>?> showPointDialog(
    List<Player>? players, {
    Player? closer,
  }) {
    final List<Player> playerList = players ?? const <Player>[];

    // The sheet grows with the player count and must end below the status bar.
    return app<NavigationService>().showAppModalBottomSheet<Map<String, int?>>(
      shouldAvoidStatusBar: true,
      builder: (BuildContext context) =>
          PointsEntrySheet(players: playerList, closer: closer),
    );
  }

  Future<bool?> showEndGame(Game? game) {
    return app<NavigationService>().showAppDialog(
      dialog: (BuildContext context) {
        final AppLocalizations l10n = context.l10n;
        final (String title, String confirmLabel, IconData icon) =
            _endGameTexts(l10n, game);

        return CaboChoiceDialog(
          icon: icon,
          content: <Widget>[
            AutoSizeText(
              title,
              style: CaboTheme.headlineMediumStyle.copyWith(
                color: CaboTheme.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
          confirmLabel: confirmLabel,
          cancelLabel: l10n.continueGameDialogButton,
        );
      },
    );
  }

  (String, String, IconData) _endGameTexts(AppLocalizations l10n, Game? game) {
    final String? uid = app<AuthService>().currentUser?.uid;
    final bool isPublic = game?.isPublic ?? false;
    final bool isOwner = isPublic && uid == game?.ownerId;

    if (isPublic && !isOwner) {
      return (
        l10n.leaveCurrentGame,
        l10n.leaveGameDialogButton,
        Icons.logout_rounded,
      );
    }
    if (isOwner) {
      return (
        l10n.finishCurrentGamePublic,
        l10n.finishGameDialogButton,
        Icons.flag_rounded,
      );
    }
    return (
      l10n.finishCurrentGame,
      l10n.finishGameDialogButton,
      Icons.flag_rounded,
    );
  }

  Future<Player?> showRoundCloserDialog({List<Player>? players}) {
    final List<Player> playerList = players ?? const <Player>[];

    return app<NavigationService>().showAppModalBottomSheet<Player>(
      builder: (BuildContext context) => RoundCloserSheet(players: playerList),
    );
  }

  Future<bool?> loadNotFinishedGame() async {
    return app<NavigationService>().showAppDialog<bool?>(
      dialog: (BuildContext context) {
        final AppLocalizations l10n = context.l10n;

        return CaboChoiceDialog(
          icon: Icons.history_rounded,
          content: <Widget>[
            Text(
              l10n.dialogTitleLoadFinishedGame,
              style: CaboTheme.headlineMediumStyle.copyWith(
                color: CaboTheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.dialogTextLoadFinishedGame,
              style: CaboTheme.bodyLargeStyle.copyWith(
                color: CaboTheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          confirmLabel: l10n.loadGameDialogButton,
          cancelLabel: l10n.notLoadGameDialogButton,
        );
      },
    );
  }
}
