import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase_providers.dart';
import '../../data/models/suggestion.dart';
import '../../data/repositories/firestore_suggestion_repository.dart';
import '../../data/repositories/suggestion_repository.dart';
import '../auth/auth_providers.dart';

final suggestionRepositoryProvider = Provider<SuggestionRepository>(
      (ref) => FirestoreSuggestionRepository(ref.watch(firestoreProvider)),
);

/// The signed-in user's suggestions, newest first. Empty when signed out.
final suggestionsProvider = StreamProvider<List<Suggestion>>((ref) {
  final uid = ref.watch(authStateProvider.select((auth) => auth.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(suggestionRepositoryProvider).watchSuggestions(uid);
});

/// One suggestion, picked out of the live list (null if it was deleted).
final suggestionProvider = Provider.autoDispose
    .family<AsyncValue<Suggestion?>, String>((ref, suggestionId) {
  return ref.watch(suggestionsProvider).whenData((suggestions) {
    for (final suggestion in suggestions) {
      if (suggestion.id == suggestionId) return suggestion;
    }
    return null;
  });
});