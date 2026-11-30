import '../models/activity.dart';

/// The activities (itinerary) of one trip. Like trips, writes go to the
/// device first, so they work offline.
abstract class ActivityRepository {
  Stream<List<Activity>> watchActivities(String uid, String tripId);

  String addActivity(String uid, String tripId, Activity activity);

  void updateActivity(String uid, String tripId, Activity activity);

  void deleteActivity(String uid, String tripId, String activityId);
}