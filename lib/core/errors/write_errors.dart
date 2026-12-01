import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firestore writes aren't awaited (so they work offline), which means a
/// write the SERVER later rejects would otherwise fail silently.
/// Repositories report those failures here; WriteErrorListener shows them.
abstract final class WriteErrors {
  static final _messages = StreamController<String>.broadcast();

  /// Friendly messages, one per failed write.
  static Stream<String> get messages => _messages.stream;

  static void report(Object error) {
    debugPrint('Write failed: $error'); // full detail for the developer
    _messages.add(friendlyWriteError(error));
  }
}

/// Turns a Firestore error into words a traveller understands.
String friendlyWriteError(Object error) {
  final code = error is FirebaseException ? error.code : null;
  return switch (code) {
    'permission-denied' => "You don't have permission to make that change.",
    'not-found' => 'That item no longer exists. It may have been deleted.',
    'resource-exhausted' =>
      'Too many changes at once. Please wait a moment and try again.',
    'unavailable' || 'deadline-exceeded' =>
      "Couldn't reach the server. Please try again.",
    _ => "Couldn't save your change. Please try again.",
  };
}
