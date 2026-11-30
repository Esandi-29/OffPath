import '../models/saved_item.dart';

/// The signed-in user's saved destinations and experiences.
/// Writes go to the device first, so saving works offline.
abstract class SavedRepository {
  /// Everything saved, newest first, live.
  Stream<List<SavedItem>> watchSaved(String uid);

  void save(String uid, SavedItem item);

  void remove(String uid, String itemId);
}