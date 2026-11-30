import 'package:cloud_firestore/cloud_firestore.dart';

/// One thing planned for a day of a trip
/// (users/{uid}/trips/{tripId}/activities/{id}).
class Activity {
  const Activity({
    required this.id,
    required this.dayNumber,
    required this.title,
    required this.createdAt,
    this.minutes,
    this.note = '',
    this.experienceId,
    this.photoUrl = '',
  });

  final String id;
  final int dayNumber; // 1 = the trip's first day
  final String title;
  final DateTime createdAt; // keeps untimed activities in the order added
  final int? minutes; // minutes after midnight (5:00 AM = 300); null = no time
  final String note;
  final String? experienceId; // set when added "From experiences"
  final String photoUrl; // the experience's photo, '' for custom activities

  bool get hasTime => minutes != null;

  /// The day this activity shows on. If the trip was shortened, activities
  /// from days that no longer exist move to the last day.
  int dayIn(int tripDayCount) => dayNumber.clamp(1, tripDayCount);

  Map<String, dynamic> toMap() => {
    'dayNumber': dayNumber,
    'title': title,
    'minutes': minutes,
    'note': note,
    'experienceId': experienceId,
    'photoUrl': photoUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory Activity.fromMap(String id, Map<String, dynamic> map) => Activity(
    id: id,
    dayNumber: (map['dayNumber'] as num?)?.toInt() ?? 1,
    title: map['title'] as String? ?? 'Untitled activity',
    minutes: (map['minutes'] as num?)?.toInt(),
    note: map['note'] as String? ?? '',
    experienceId: map['experienceId'] as String?,
    photoUrl: map['photoUrl'] as String? ?? '',
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime(2000),
  );

  /// Timeline order: timed activities by time, then untimed ones in the
  /// order they were added.
  static int compare(Activity a, Activity b) {
    if (a.hasTime && b.hasTime) return a.minutes!.compareTo(b.minutes!);
    if (a.hasTime) return -1; // timed before untimed
    if (b.hasTime) return 1;
    return a.createdAt.compareTo(b.createdAt);
  }
}