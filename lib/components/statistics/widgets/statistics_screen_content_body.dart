import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/components/statistics/cubit/statistics_cubit.dart';
import 'package:cabo/components/statistics/widgets/data_table.dart';
import 'package:cabo/components/statistics/widgets/round_row.dart';
import 'package:cabo/components/statistics/widgets/statistic_info_card.dart';
import 'package:cabo/components/statistics/widgets/title_cell.dart';
import 'package:cabo/domain/player/data/player.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cabo/common/presentation/widgets/context_extensions.dart';

class StatisticsScreenContentBody extends StatelessWidget {
  const StatisticsScreenContentBody({super.key});

  @override
  Widget build(BuildContext context) {
    final StatisticsCubit cubit = context.watch<StatisticsCubit>();
    final StatisticsState state = cubit.state;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  StatisticInfoCard(
                    title: context.l10n.statsCardRound,
                    content: (state.players.firstOrNull?.rounds.length ?? 0)
                        .toString(),
                  ),
                  StatisticInfoCard(
                    title: context.l10n.statsCardTime,
                    shouldBeTimer: true,
                  ),
                ],
              ),
            ),
            Flexible(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12.0),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: CaboTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(CaboTheme.cardRadius),
                  border: Border.all(color: CaboTheme.outlineVariant),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: CaboTheme.cardShadow,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: (state.players.isEmpty)
                    ? Center(child: Text(context.l10n.statsScreenNoPlayers))
                    : LayoutBuilder(
                        builder:
                            (
                              BuildContext context,
                              BoxConstraints constraints,
                            ) => _buildTable(cubit, constraints.maxWidth),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable(StatisticsCubit cubit, double availableWidth) {
    final List<Player> players = cubit.state.players;
    final double cellWidth = CaboDataTable.columnWidth(
      availableWidth: availableWidth,
      columnCount: players.length,
    );

    return CaboDataTable(
      titleCells: _buildTitleCells(cubit.state, cellWidth),
      rounds: _buildRounds(players, cubit, cellWidth),
      cubit: cubit,
    );
  }

  List<TitleCell> _buildTitleCells(StatisticsState state, double cellWidth) {
    final String? dealerName = state.game?.currentDealerName;

    return state.players
        .map(
          (Player player) => TitleCell(
            player: player,
            isDealer: player.name == dealerName,
            isLastColumn: player == state.players.last,
            width: cellWidth,
          ),
        )
        .toList();
  }

  List<Widget> _buildRounds(
    List<Player> players,
    StatisticsCubit cubit,
    double cellWidth,
  ) {
    final int lastIndex = players.first.rounds.length - 1;

    return <Widget>[
      for (int i = 0; i <= lastIndex; i++)
        RoundRow(
          rounds: players.map((Player player) => player.rounds[i]).toList(),
          isLastRound: i == lastIndex,
          onTap: () => cubit.closeRound(index: lastIndex),
          cellWidth: cellWidth,
        ),
    ];
  }
}
