import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase_providers.dart';
import '../../data/models/activity.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/firestore_activity_repository.dart';
import '../auth/auth_providers.dart';
import '../trips/trip_providers.dart';

final activityRepositoryProvider = Provider<ActivityRepository>(
      (ref) => FirestoreActivityRepository(ref.watch(firestoreProvider)),
);

/// One trip, picked out of the live trips list (null if it was deleted).
final tripProvider =
Provider.autoDispose.family<AsyncValue<Trip?>, String>((ref, tripId) {
  return ref.watch(tripsProvider).whenData((trips) {
    for (final trip in trips) {
      if (trip.id == tripId) return trip;
    }
    return null;
  });
});

/// The activities of one trip, live. Stops listening when the screen closes.
final activitiesProvider = StreamProvider.autoDispose
    .family<List<Activity>, String>((ref, tripId) {
  final uid = ref.watch(authStateProvider.select((auth) => auth.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(activityRepositoryProvider).watchActivities(uid, tripId);
});