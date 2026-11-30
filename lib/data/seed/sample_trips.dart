import '../models/activity.dart';
import '../models/destination.dart';
import '../models/experience.dart';
import '../models/trip.dart';
import '../repositories/activity_repository.dart';
import '../repositories/trip_repository.dart';

/// Debug helper: adds three example trips (upcoming, happening now and past)
/// so My trips can be tested before the trip form exists.
/// Returns how many trips were added.
int addSampleTrips(
    TripRepository repository,
    String uid,
    List<Destination> destinations,
    ) {
  final now = DateTime.now();
  DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);

  final plans = [
    ('narangala', 'Hill escape', day(23), day(29)),
    ('lake-bohinj', 'Alpine week', day(-1), day(2)),
    ('mardin', 'Old town walk', day(-40), day(-37)),
  ];

  var added = 0;
  for (final (id, title, start, end) in plans) {
    final matches = destinations.where((d) => d.id == id);
    if (matches.isEmpty) continue;
    final destination = matches.first;
    repository.addTrip(
      uid,
      Trip(
        id: '', // Firestore makes the real id
        title: title,
        destinationId: destination.id,
        destinationName: destination.name,
        country: destination.country,
        photoUrl: destination.photo.url,
        startDate: start,
        endDate: end,
      ),
    );
    added++;
  }
  return added;
}

/// Debug helper: adds example activities to [trip] (two from the
/// destination's experiences, two custom) so the timeline can be tested
/// before the activity form exists. Returns how many were added.
int addSampleActivities(
    ActivityRepository repository,
    String uid,
    Trip trip,
    List<Experience> experiences,
    ) {
  final now = DateTime.now();
  final plans = <Activity>[
    if (experiences.isNotEmpty)
      Activity(
        id: '',
        dayNumber: 1,
        title: experiences[0].title,
        minutes: 5 * 60, // 5:00 AM
        note: 'Bring a torch',
        experienceId: experiences[0].id,
        photoUrl: experiences[0].photo.url,
        createdAt: now,
      ),
    Activity(
      id: '',
      dayNumber: 1,
      title: 'Lunch in the village',
      minutes: 13 * 60, // 1:00 PM
      createdAt: now,
    ),
    Activity(
      id: '',
      dayNumber: 1,
      title: 'Bus back to the town',
      createdAt: now, // no time
    ),
    if (experiences.length > 1 && trip.dayCount > 1)
      Activity(
        id: '',
        dayNumber: 2,
        title: experiences[1].title,
        minutes: 9 * 60 + 30, // 9:30 AM
        experienceId: experiences[1].id,
        photoUrl: experiences[1].photo.url,
        createdAt: now,
      ),
  ];

  for (final activity in plans) {
    repository.addActivity(uid, trip.id, activity);
  }
  return plans.length;
}