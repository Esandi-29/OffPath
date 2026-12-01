import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/write_errors.dart';
import '../models/activity.dart';
import 'activity_repository.dart';

class FirestoreActivityRepository implements ActivityRepository {
  FirestoreActivityRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _activities(
      String uid, String tripId) =>
      _db
          .collection('users')
          .doc(uid)
          .collection('trips')
          .doc(tripId)
          .collection('activities');

  @override
  Stream<List<Activity>> watchActivities(String uid, String tripId) =>
      _activities(uid, tripId).snapshots().map((snapshot) => snapshot.docs
          .map((doc) => Activity.fromMap(doc.id, doc.data()))
          .toList());

  // Not awaited, for the same offline reason as the trip writes.

  @override
  String addActivity(String uid, String tripId, Activity activity) {
    final doc = _activities(uid, tripId).doc();
    doc.set({
      ...activity.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
    return doc.id;
  }

  @override
  void updateActivity(String uid, String tripId, Activity activity) {
    _activities(uid, tripId).doc(activity.id).update({
      ...activity.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
  }

  @override
  void deleteActivity(String uid, String tripId, String activityId) {
    _activities(uid, tripId).doc(activityId).delete().catchError(_logError);
  }

  // Shown to the user as a snackbar (see WriteErrors).
  static void _logError(Object error) => WriteErrors.report(error);
}