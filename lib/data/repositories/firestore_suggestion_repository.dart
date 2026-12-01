import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/write_errors.dart';
import '../models/suggestion.dart';
import 'suggestion_repository.dart';

class FirestoreSuggestionRepository implements SuggestionRepository {
  FirestoreSuggestionRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _suggestions(String uid) =>
      _db.collection('users').doc(uid).collection('suggestions');

  @override
  Stream<List<Suggestion>> watchSuggestions(String uid) => _suggestions(uid)
      .orderBy('sentAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
      .map((doc) => Suggestion.fromMap(doc.id, doc.data()))
      .toList());

  // Writes aren't awaited (works offline). If the server rejects one, for
  // example because the rules say it's already reviewed, WriteErrors tells
  // the user.

  @override
  String addSuggestion(String uid, Suggestion suggestion) {
    final doc = _suggestions(uid).doc();
    doc.set({
      ...suggestion.toMap(),
      'status': 'pending', // the rules only accept new suggestions as pending
      'sentAt': Timestamp.now(), // phone time, so ordering works offline
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
    return doc.id;
  }

  @override
  void updateSuggestion(String uid, Suggestion suggestion) {
    _suggestions(uid).doc(suggestion.id).update({
      ...suggestion.toMap(), // status and reviewNote are not touched
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError(_logError);
  }

  @override
  void deleteSuggestion(String uid, String suggestionId) {
    _suggestions(uid).doc(suggestionId).delete().catchError(_logError);
  }

  static void _logError(Object error) => WriteErrors.report(error);
}