import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/domain/game/game.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:flutter/material.dart';

/// Tab that hangs below the "start game" card while a game is unfinished:
/// title, number of played rounds and the players with their current score.
/// The whole tab continues the game on tap.
class RunningGameTab extends StatelessWidget {
  const RunningGameTab({required this.game, required this.onTap, super.key});

  static const int _maxPills = 6;

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _buildSemanticsLabel(context),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: CaboTheme.m3Primary,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _RunningGameTabHeader(playedRounds: game.playedRounds),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: _buildPills()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Shows every player up to the limit; beyond it the last slot counts the
  // hidden players instead.
  List<Widget> _buildPills() {
    final List<Player> players = game.players;
    if (players.length <= _maxPills) {
      return players.map(_buildPlayerPill).toList();
    }
    final int visibleCount = _maxPills - 1;
    final int hiddenCount = players.length - visibleCount;
    return <Widget>[
      ...players.take(visibleCount).map(_buildPlayerPill),
      _ScorePill(label: '+$hiddenCount'),
    ];
  }

  Widget _buildPlayerPill(Player player) {
    return _ScorePill(label: player.name, score: player.totalPoints);
  }

  String _buildSemanticsLabel(BuildContext context) {
    final List<String> parts = <String>[
      context.l10n.mainMenuRunningGameTitle,
      context.l10n.mainMenuRunningGameRounds(game.playedRounds),
      ...game.players.map(
        (Player player) =>
            '${player.name} '
            '${context.l10n.endGameRankingPoints(player.totalPoints)}',
      ),
    ];
    return parts.join(', ');
  }
}

class _RunningGameTabHeader extends StatelessWidget {
  const _RunningGameTabHeader({required this.playedRounds});

  final int playedRounds;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color foregroundColor = CaboTheme.onPrimary;

    return Row(
      children: <Widget>[
        Icon(Icons.history_rounded, size: 24, color: foregroundColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.l10n.mainMenuRunningGameTitle,
                style: textTheme.bodyLarge?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.mainMenuRunningGameRounds(playedRounds),
                style: textTheme.labelSmall?.copyWith(
                  color: foregroundColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: foregroundColor),
      ],
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.label, this.score});

  final String label;
  final int? score;

  @override
  Widget build(BuildContext context) {
    // The score keeps the bold label weight, the name is set lighter so the
    // score stands out without a second accent color.
    final TextStyle? labelStyle = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(color: CaboTheme.onPrimary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: CaboTheme.iconBadgeOverlay,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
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
