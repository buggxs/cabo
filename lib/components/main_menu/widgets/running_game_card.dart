import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';
import 'package:cabo/domain/game/game.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:flutter/material.dart';

/// Subdued card on the main menu that points to the unfinished game and opens
/// it on tap: title, number of played rounds and every player with their
/// current score.
class RunningGameCard extends StatelessWidget {
  const RunningGameCard({required this.game, required this.onTap, super.key});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CaboTheme.surfaceContainer,
      borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
            border: Border.all(color: CaboTheme.outlineVariant),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _RunningGameHeader(playedRounds: game.playedRounds),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: game.players
                    .map((Player player) => _PlayerScoreChip(player: player))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RunningGameHeader extends StatelessWidget {
  const _RunningGameHeader({required this.playedRounds});

  final int playedRounds;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Icon(Icons.history_rounded, size: 24, color: CaboTheme.m3Primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.l10n.mainMenuRunningGameTitle,
                style: textTheme.bodyLarge?.copyWith(
                  color: CaboTheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.mainMenuRunningGameRounds(playedRounds),
                style: textTheme.labelSmall?.copyWith(
                  color: CaboTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: CaboTheme.onSurfaceVariant),
      ],
    );
  }
}

class _PlayerScoreChip extends StatelessWidget {
  const _PlayerScoreChip({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: CaboTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Flexible(
            child: Text(
              player.name,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
                color: CaboTheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${player.totalPoints}',
            style: textTheme.labelLarge?.copyWith(color: CaboTheme.m3Primary),
          ),
        ],
      ),
    );
  }
}
