import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase_providers.dart';
import '../../data/models/destination.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/firestore_interests_repository.dart';
import '../../data/repositories/interests_repository.dart';
import '../auth/auth_providers.dart';
import '../destination/destination_providers.dart';
import '../trips/trip_providers.dart';
import 'picked_for_you.dart';

final interestsRepositoryProvider = Provider<InterestsRepository>(
      (ref) => FirestoreInterestsRepository(ref.watch(firestoreProvider)),
);

/// The signed-in user's interests, live. Empty when signed out.
final interestsProvider = StreamProvider<List<String>>((ref) {
  final uid = ref.watch(authStateProvider.select((auth) => auth.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(interestsRepositoryProvider).watchInterests(uid);
});

/// Saves the user's interests (from the sheet or the first-time card).
void saveInterests(WidgetRef ref, List<String> interests) {
  final uid = ref.read(authStateProvider).value?.uid;
  if (uid == null) return;
  ref.read(interestsRepositoryProvider).setInterests(uid, interests);
}

/// Picked for you: worked out from three live lists (destinations,
/// interests and trips), so it updates whenever any of them changes.
final pickedForYouProvider = Provider<AsyncValue<List<Destination>>>((ref) {
  final interests = ref.watch(interestsProvider);
  final destinations = ref.watch(destinationsProvider).value ?? const [];
  final trips = ref.watch(tripsProvider).value ?? const <Trip>[];
  final visitedIds = {
    for (final trip in trips)
      if (trip.visited == true) trip.destinationId,
  };

  return interests.whenData((chosen) => pickedForYou(
    destinations,
    interests: chosen,
    visitedIds: visitedIds,
  ));
});