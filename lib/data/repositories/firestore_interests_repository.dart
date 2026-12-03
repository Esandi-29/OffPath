import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/write_errors.dart';
import 'interests_repository.dart';

class FirestoreInterestsRepository implements InterestsRepository {
  FirestoreInterestsRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<List<String>> watchInterests(String uid) =>
      _profile(uid).snapshots().map((doc) {
        final raw = doc.data()?['interests'];
        // Safe read: anything that isn't a list of strings counts as none.
        return raw is List ? raw.whereType<String>().toList() : <String>[];
      });

  @override
  void setInterests(String uid, List<String> interests) {
    // merge: true changes only this field, not the name or email.
    // Not awaited, so it works offline like the other writes.
    _profile(uid)
        .set({'interests': interests}, SetOptions(merge: true))
        .catchError(WriteErrors.report);
  }
}