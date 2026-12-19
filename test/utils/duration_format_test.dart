import 'package:cabo/misc/utils/duration_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? format(Duration duration) =>
      formatCompactDuration(duration, hoursUnit: 'h', minutesUnit: 'min');

  test('shows only minutes below one hour', () {
    expect(format(const Duration(minutes: 59, seconds: 40)), '59 min');
  });

  test('shows hours and zero padded minutes from one hour on', () {
    expect(format(const Duration(hours: 2, minutes: 5)), '2 h 05 min');
  });

  test('returns null for a negative duration', () {
    expect(format(const Duration(minutes: -3)), isNull);
  });
}
