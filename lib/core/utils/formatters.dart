import '../l10n/app_strings.dart';

String formatCurrency(double amount) {
  final isWhole = amount == amount.roundToDouble();
  final numStr = isWhole
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
  return '$numStr ${AppStrings.currency}';
}

String formatDateIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String formatShortDate(String dateIso) {
  final d = DateTime.tryParse(dateIso);
  if (d == null) return dateIso;
  return '${d.day} ${_months[d.month - 1]}';
}

String formatRelativeDateChip(DateTime d, int index) {
  if (index == 0) return 'Today';
  if (index == 1) return 'Tomorrow';
  return '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
}

String formatDateRange(String startIso, String? endIso) {
  if (endIso == null || endIso == startIso) {
    return formatShortDate(startIso);
  }
  final start = DateTime.tryParse(startIso);
  final end = DateTime.tryParse(endIso);
  if (start == null || end == null) return '$startIso - $endIso';
  if (start.month == end.month && start.year == end.year) {
    return '${start.day}-${end.day} ${_months[end.month - 1]}';
  }
  return '${start.day} ${_months[start.month - 1]} - ${end.day} ${_months[end.month - 1]}';
}

String formatTimestamp(DateTime dt) {
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${_months[dt.month - 1]}, $hh:$mm';
}
