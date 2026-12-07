import 'dart:async';

import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/common/presentation/widgets/scroll_edge_fade.dart';
import 'package:cabo/components/statistics/cubit/statistics_cubit.dart';
import 'package:cabo/components/statistics/widgets/title_cell.dart';
import 'package:cabo/core/app_service_locator.dart';
import 'package:cabo/domain/game/game_service.dart';
import 'package:flutter/material.dart';

class CaboDataTable extends StatefulWidget {
  const CaboDataTable({
    super.key,
    required this.titleCells,
    required this.rounds,
    required this.cubit,
  });

  final List<TitleCell> titleCells;
  final List<Widget> rounds;
  final StatisticsCubit cubit;

  /// Width of one player column: the columns share [availableWidth] evenly
  /// but never get narrower than [CaboTheme.minCellWidth].
  static double columnWidth({
    required double availableWidth,
    required int columnCount,
  }) {
    if (columnCount < 1) {
      return CaboTheme.minCellWidth;
    }
    final double sharedWidth = availableWidth / columnCount;
    return sharedWidth < CaboTheme.minCellWidth
        ? CaboTheme.minCellWidth
        : sharedWidth;
  }

  @override
  State<CaboDataTable> createState() => _CaboDataTableState();
}

class _CaboDataTableState extends State<CaboDataTable>
    with WidgetsBindingObserver {
  final ScrollController _horizontal = ScrollController(),
      _vertical = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        ScrollEdgeFade(
          axis: Axis.horizontal,
          child: SingleChildScrollView(
            controller: _horizontal,
            scrollDirection: Axis.horizontal,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Sticky header
                Material(
                  elevation: _vertical.hasClients && _vertical.offset > 0
                      ? 2
                      : 0,
                  color: CaboTheme.surfaceContainerHigh,
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    children: widget.titleCells,
                  ),
                ),
                // Scrollable content
                Flexible(
                  child: SingleChildScrollView(
                    controller: _vertical,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: widget.rounds,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      unawaited(
        app<GameService>().saveLastPlayedGame(widget.cubit.state.game!),
      );
    }
  }

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
