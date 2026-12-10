import 'package:cabo/common/presentation/widgets/cabo_theme.dart';
import 'package:cabo/components/statistics/widgets/data_table.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Table width on an iPhone 16e: 390 pt minus page margins and border.
  const double smallPhoneTableWidth = 348;

  group('CaboDataTable.columnWidth', () {
    test('three players share the width of a small phone', () {
      final double width = CaboDataTable.columnWidth(
        availableWidth: smallPhoneTableWidth,
        columnCount: 3,
      );

      expect(width, smallPhoneTableWidth / 3);
    });

    test('falls back to the minimum width when the players do not fit', () {
      final double width = CaboDataTable.columnWidth(
        availableWidth: smallPhoneTableWidth,
        columnCount: 6,
      );

      expect(width, CaboTheme.minCellWidth);
    });
  });
}
