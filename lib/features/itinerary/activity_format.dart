import 'package:intl/intl.dart';

import '../../data/models/activity.dart';

final _clock = DateFormat('h:mm a'); // 12-hour, e.g. 5:00 AM
final _dayMonth = DateFormat('d MMM');
final _weekdayDayMonth = DateFormat('EEE, d MMM');

/// "5:00 AM", or "" when the activity has no time.
String formatActivityTime(int? minutes) {
  if (minutes == null) return '';
  return _clock.format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));
}

/// The calendar date of a trip day (day 1 = the start date).
DateTime dateOfDay(DateTime tripStart, int dayNumber) =>
    DateTime(tripStart.year, tripStart.month, tripStart.day + dayNumber - 1);

/// Day chip text, e.g. "Day 1 · 12 Mar".
String formatDayChip(DateTime tripStart, int dayNumber) =>
    'Day $dayNumber · ${_dayMonth.format(dateOfDay(tripStart, dayNumber))}';

/// Longer form for the add sheet, e.g. "Fri, 12 Mar".
String formatDayLong(DateTime tripStart, int dayNumber) =>
    _weekdayDayMonth.format(dateOfDay(tripStart, dayNumber));

/// The activities shown on [dayNumber], in timeline order.
List<Activity> activitiesForDay(
    List<Activity> all,
    int dayNumber,
    int tripDayCount,
    ) =>
    all.where((a) => a.dayIn(tripDayCount) == dayNumber).toList()
      ..sort(Activity.compare);