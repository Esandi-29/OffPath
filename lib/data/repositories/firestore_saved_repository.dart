import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/saved_item.dart';
import 'saved_repository.dart';

class FirestoreSavedRepository implements SavedRepository {
  FirestoreSavedRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _saved(String uid) =>
      _db.collection('users').doc(uid).collection('saved');

  @override
  Stream<List<SavedItem>> watchSaved(String uid) => _saved(uid)
      .orderBy('savedAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
      .map((doc) => SavedItem.fromMap(doc.id, doc.data()))
      .toList());

  // Not awaited, for the same offline reason as trips and activities.
  // set() with the fixed id means saving twice just overwrites the same doc.

  @override
  void save(String uid, SavedItem item) {
    _saved(uid).doc(item.id).set(item.toMap()).catchError(_logError);
  }

  @override
  void remove(String uid, String itemId) {
    _saved(uid).doc(itemId).delete().catchError(_logError);
  }

  static void _logError(Object error) =>
      debugPrint('Saved write failed: $error');
}