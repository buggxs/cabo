/// Formats [duration] compactly: minutes only below one hour (`12 min`),
/// hours and zero padded minutes from one hour on (`1 h 05 min`). Returns
/// null for negative durations, e.g. when the device clock went backwards.
String? formatCompactDuration(
  Duration duration, {
  required String hoursUnit,
  required String minutesUnit,
}) {
  if (duration.isNegative) {
    return null;
  }
  final int hours = duration.inHours;
  final int minutes = duration.inMinutes.remainder(Duration.minutesPerHour);
  if (hours == 0) {
    return '$minutes $minutesUnit';
  }
  final String paddedMinutes = minutes.toString().padLeft(2, '0');
  return '$hours $hoursUnit $paddedMinutes $minutesUnit';
}
