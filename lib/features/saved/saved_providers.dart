import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase_providers.dart';
import '../../data/models/saved_item.dart';
import '../../data/repositories/firestore_saved_repository.dart';
import '../../data/repositories/saved_repository.dart';
import '../auth/auth_providers.dart';

final savedRepositoryProvider = Provider<SavedRepository>(
      (ref) => FirestoreSavedRepository(ref.watch(firestoreProvider)),
);

/// Everything the signed-in user has saved, newest first. Empty when signed out.
final savedItemsProvider = StreamProvider<List<SavedItem>>((ref) {
  final uid = ref.watch(authStateProvider.select((auth) => auth.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(savedRepositoryProvider).watchSaved(uid);
});

/// Just the ids, for a quick "is this saved?" check on every heart.
final savedIdsProvider = Provider<Set<String>>((ref) {
  final items = ref.watch(savedItemsProvider).value ?? const <SavedItem>[];
  return {for (final item in items) item.id};
});

/// Saves [item], or removes it if it's already saved.
/// Returns true if the item is saved afterwards.
bool toggleSaved(WidgetRef ref, SavedItem item) {
  final uid = ref.read(authStateProvider).value?.uid;
  if (uid == null) return false;
  final repository = ref.read(savedRepositoryProvider);
  final isSaved = ref.read(savedIdsProvider).contains(item.id);
  if (isSaved) {
    repository.remove(uid, item.id);
  } else {
    repository.save(uid, item.withSavedAt(DateTime.now()));
  }
  return !isSaved;
}