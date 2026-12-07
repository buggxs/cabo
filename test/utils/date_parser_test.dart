import 'package:cabo/misc/utils/date_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('toDayLabel', () {
    final DateTime date = DateTime(2026, 12, 6);

    test('uses the month name and order of the app language', () {
      expect(date.toDayLabel('de'), '6. Dez. 2026');
      expect(date.toDayLabel('en'), 'Dec 6, 2026');
    });
  });
}
