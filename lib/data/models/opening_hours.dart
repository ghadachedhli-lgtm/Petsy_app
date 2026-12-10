class DailyHours {
  final int openMinute;
  final int closeMinute;

  const DailyHours({required this.openMinute, required this.closeMinute});

  bool isOpenAtMinute(int minuteOfDay) {
    if (closeMinute >= openMinute) {
      return minuteOfDay >= openMinute && minuteOfDay < closeMinute;
    }
    // Overnight schedule (e.g., 18:00 - 02:00)
    return minuteOfDay >= openMinute || minuteOfDay < closeMinute;
  }

  DailyHours copyWith({int? openMinute, int? closeMinute}) => DailyHours(
        openMinute: openMinute ?? this.openMinute,
        closeMinute: closeMinute ?? this.closeMinute,
      );
}

class OpeningHours {
  final bool is24x7;
  final Map<int, DailyHours> schedule;
  final String displaySummary;

  const OpeningHours({
    this.is24x7 = false,
    this.schedule = const {},
    required this.displaySummary,
  });

  /// Computes whether the place is open at [now] from structured weekday hours.
  bool isOpenAt(DateTime now) {
    if (is24x7) return true;
    final today = schedule[now.weekday];
    if (today == null) return false;
    final minuteOfDay = now.hour * 60 + now.minute;
    return today.isOpenAtMinute(minuteOfDay);
  }

  OpeningHours copyWith({
    bool? is24x7,
    Map<int, DailyHours>? schedule,
    String? displaySummary,
  }) =>
      OpeningHours(
        is24x7: is24x7 ?? this.is24x7,
        schedule: schedule ?? this.schedule,
        displaySummary: displaySummary ?? this.displaySummary,
      );

  /// Helper to build a Mon-Sat (or custom weekdays) schedule.
  factory OpeningHours.weekdays({
    required List<int> days,
    required int openHour,
    int openMinute = 0,
    required int closeHour,
    int closeMinute = 0,
    required String summary,
  }) {
    final hours = DailyHours(
      openMinute: openHour * 60 + openMinute,
      closeMinute: closeHour * 60 + closeMinute,
    );
    return OpeningHours(
      schedule: {for (final d in days) d: hours},
      displaySummary: summary,
    );
  }
}
