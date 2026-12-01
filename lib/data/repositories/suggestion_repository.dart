import '../models/suggestion.dart';

/// The signed-in user's hidden-gem suggestions.
abstract class SuggestionRepository {
  /// All suggestions, newest first, live.
  Stream<List<Suggestion>> watchSuggestions(String uid);

  /// Saves a new suggestion as pending and returns its id.
  String addSuggestion(String uid, Suggestion suggestion);

  /// Saves edits to a pending suggestion.
  void updateSuggestion(String uid, Suggestion suggestion);

  void deleteSuggestion(String uid, String suggestionId);
}