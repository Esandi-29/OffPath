import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/write_errors.dart';
import '../models/trip.dart';
import 'trip_repository.dart';

class FirestoreTripRepository implements TripRepository {
  FirestoreTripRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _trips(String uid) =>
      _db.collection('users').doc(uid).collection('trips');

  @override
  Stream<List<Trip>> watchTrips(String uid) => _trips(uid)
      .orderBy('startDate')
      .snapshots()
      .map((snapshot) => snapshot.docs
      .map((doc) => Trip.fromMap(doc.id, doc.data()))
      .toList());

  // The writes below are not awaited on purpose. Firestore saves them on the
  // device straight away, but the Future only finishes when the server
  // confirms, which never happens offline. The live stream above already
  // shows the change, so the app doesn't need to wait.

  @override
  String addTrip(String uid, Trip trip) {
    final doc = _trips(uid).doc(); // new random id, made on the device
    doc.set({
      ...trip.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
    return doc.id;
  }

  @override
  void updateTrip(String uid, Trip trip) {
    _trips(uid).doc(trip.id).update({
      ...trip.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
  }

  /// Firestore doesn't delete a document's subcollections with it, so the
  /// trip's activities are deleted first, in the same batch.
  @override
  void deleteTrip(String uid, String tripId) {
    final trip = _trips(uid).doc(tripId);
    trip.collection('activities').get().then((activities) {
      final batch = _db.batch();
      for (final doc in activities.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(trip);
      return batch.commit();
    }).catchError(_logError);
  }

  // Only the one field changes, so nothing else in the trip is overwritten.
  @override
  void setVisited(String uid, String tripId, bool visited) {
    _trips(uid).doc(tripId).update({
      'visited': visited,
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
  }

  // Shown to the user as a snackbar (see WriteErrors).
  static void _logError(Object error) => WriteErrors.report(error);
}