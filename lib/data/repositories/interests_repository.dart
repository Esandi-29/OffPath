/// The signed-in user's travel interests (category ids, e.g. ['nature']),
/// stored on their users/{uid} profile document.
abstract class InterestsRepository {
  /// The current interests, live. Empty if none chosen yet.
  Stream<List<String>> watchInterests(String uid);

  void setInterests(String uid, List<String> interests);
}