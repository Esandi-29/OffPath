import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/core/utils/validators.dart';
import 'package:offpath/data/models/activity.dart';
import 'package:offpath/features/itinerary/activity_format.dart';

Activity activity(
    String title, {
      int day = 1,
      int? minutes,
      int addedOrder = 0,
    }) =>
    Activity(
      id: title,
      dayNumber: day,
      title: title,
      minutes: minutes,
      createdAt: DateTime(2026, 11, 30, 12, addedOrder),
    );

void main() {
  group('Activity times', () {
    test('minutes after midnight show in 12-hour format', () {
      expect(formatActivityTime(5 * 60), '5:00 AM');
      expect(formatActivityTime(13 * 60 + 30), '1:30 PM');
      expect(formatActivityTime(0), '12:00 AM');
      expect(formatActivityTime(null), '');
    });
  });

  group('Timeline order', () {
    test('timed activities by time, then untimed in the order added', () {
      final day = activitiesForDay(
        [
          activity('Bus back', addedOrder: 1),
          activity('Lunch', minutes: 13 * 60),
          activity('Souvenirs', addedOrder: 2),
          activity('Sunrise hike', minutes: 5 * 60),
        ],
        1,
        7,
      );
      expect(day.map((a) => a.title),
          ['Sunrise hike', 'Lunch', 'Bus back', 'Souvenirs']);
    });

    test('only the selected day is shown', () {
      final day2 = activitiesForDay(
        [activity('Day one', day: 1), activity('Day two', day: 2)],
        2,
        7,
      );
      expect(day2.map((a) => a.title), ['Day two']);
    });

    test('activities beyond a shortened trip move to the last day', () {
      final lastDay = activitiesForDay(
        [activity('Was on day 6', day: 6)],
        3,
        3, // the trip is now only 3 days long
      );
      expect(lastDay.map((a) => a.title), ['Was on day 6']);
    });
  });

  group('Day labels', () {
    test('day chips count from the start date', () {
      final start = DateTime(2027, 3, 12);
      expect(formatDayChip(start, 1), 'Day 1 · 12 Mar');
      expect(formatDayChip(start, 3), 'Day 3 · 14 Mar');
      expect(formatDayLong(start, 1), 'Fri, 12 Mar');
    });

    test('days carry over into the next month', () {
      expect(formatDayChip(DateTime(2027, 3, 30), 3), 'Day 3 · 1 Apr');
    });
  });

  group('Activity form validators', () {
    test('title is required and at most 60 characters', () {
      expect(Validators.activityTitle(' '), 'Please enter an activity title.');
      expect(Validators.activityTitle('a' * 61),
          'Title must be 60 characters or fewer.');
      expect(Validators.activityTitle('Lunch in the village'), isNull);
    });

    test('note is optional but at most 200 characters', () {
      expect(Validators.activityNote(''), isNull);
      expect(Validators.activityNote('a' * 201),
          'Note must be 200 characters or fewer.');
    });
  });
}