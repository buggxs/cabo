import 'dart:math';

import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/components/main_menu/widgets/running_game_tab_header.dart';
import 'package:cabo/domain/game/game.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:cabo/misc/utils/date_parser.dart';
import 'package:cabo/misc/utils/duration_format.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Outlined tab that hangs below the "start game" card while a game is
/// unfinished: title, played rounds, play time and the players with their
/// current score on a softly tinted ground. The whole tab continues the game
/// on tap.
class RunningGameTab extends StatelessWidget {
  const RunningGameTab({required this.game, required this.onTap, super.key});

  static const int _maxPills = 6;
  static const double _borderWidth = 2;
  static const String _detailsSeparator = ' · ';
  static const BorderRadius _borderRadius = BorderRadius.vertical(
    bottom: Radius.circular(CaboTheme.cardRadius),
  );

  final Game game;
  final VoidCallback onTap;

  // Side edge of the tab; also drawn behind the rounded bottom corners of
  // the start card, so the tab joins the card without a gap.
  static BorderSide get borderSide =>
      BorderSide(color: CaboTheme.m3Primary, width: _borderWidth);

  @override
  Widget build(BuildContext context) {
    final String details = _buildDetails(context);
    final String? startedAt = _buildStartedAt(context);

    return Semantics(
      button: true,
      label: _buildSemanticsLabel(context, <String?>[details, startedAt]),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _borderRadius,
          child: Ink(
            decoration: _decoration,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                RunningGameTabHeader(details: details, startedAt: startedAt),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: CaboTheme.m3Primary.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: _buildPills()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Open at the top, so the tab hangs below the edge of the start card. The
  // faint vertical tint gives the transparent ground a little depth.
  BoxDecoration get _decoration {
    final Color tint = CaboTheme.m3Primary;
    return BoxDecoration(
      borderRadius: _borderRadius,
      border: Border(left: borderSide, right: borderSide, bottom: borderSide),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          tint.withValues(alpha: 0.06),
          tint.withValues(alpha: 0.02),
        ],
      ),
    );
  }

  String _buildDetails(BuildContext context) {
    final String rounds = context.l10n.mainMenuRunningGameRounds(
      game.playedRounds,
    );
    final Duration? duration = game.duration;
    final String? playTime = duration == null
        ? null
        : formatCompactDuration(
            duration,
            hoursUnit: context.l10n.endGameDurationUnitHours,
            minutesUnit: context.l10n.endGameDurationUnitMinutes,
          );
    return playTime == null ? rounds : '$rounds$_detailsSeparator$playTime';
  }

  String? _buildStartedAt(BuildContext context) {
    final String? startedAt = game.startedAt;
    final DateTime? startedDate = startedAt == null
        ? null
        : DateFormat().parseCaboDateString(startedAt);
    if (startedDate == null) {
      return null;
    }
    final String formatted = DateFormat.yMd(
      context.l10n.localeName,
    ).add_Hm().format(startedDate);
    return context.l10n.mainMenuRunningGameStartedAt(formatted);
  }

  // In Cabo the lowest score leads. Before the first round everybody has 0,
  // so nobody is highlighted; on a tie every leader is.
  int? get _leadingScore {
    if (!game.hasRounds || game.players.isEmpty) {
      return null;
    }
    return game.players.map((Player player) => player.totalPoints).reduce(min);
  }

  // Shows every player up to the limit; beyond it the last slot counts the
  // hidden players instead.
  List<Widget> _buildPills() {
    final int? leadingScore = _leadingScore;
    final List<Player> players = game.players;
    final bool hasHiddenPlayers = players.length > _maxPills;
    final int visibleCount = hasHiddenPlayers ? _maxPills - 1 : players.length;
    return <Widget>[
      ...players
          .take(visibleCount)
          .map(
            (Player player) => _ScorePill(
              label: player.name,
              score: player.totalPoints,
              isLeading: player.totalPoints == leadingScore,
            ),
          ),
      if (hasHiddenPlayers)
        _ScorePill(label: '+${players.length - visibleCount}'),
    ];
  }

  String _buildSemanticsLabel(BuildContext context, List<String?> details) {
    final List<String> parts = <String>[
      context.l10n.mainMenuRunningGameTitle,
      ...details.nonNulls,
      ...game.players.map(
        (Player player) =>
            '${player.name} '
            '${context.l10n.endGameRankingPoints(player.totalPoints)}',
      ),
    ];
    return parts.join(', ');
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.label, this.score, this.isLeading = false});

  final String label;
  final int? score;
  final bool isLeading;

  @override
  Widget build(BuildContext context) {
    final Color color = CaboTheme.m3Primary;
    // The score keeps the bold label weight, the name is set lighter so the
    // score stands out without a second accent color.
    final TextStyle? labelStyle = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(color: color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isLeading ? 0.16 : 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: isLeading ? 0.9 : 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (isLeading) ...<Widget>[
            Icon(Icons.emoji_events_rounded, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: labelStyle?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          if (score != null) ...<Widget>[
            const SizedBox(width: 8),
            Text('$score', style: labelStyle),
          ],
        ],
      ),
    );
  }
}
