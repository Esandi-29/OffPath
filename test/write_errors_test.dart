import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offpath/core/errors/write_errors.dart';
import 'package:offpath/core/widgets/write_error_listener.dart';

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  group('friendlyWriteError', () {
    test('explains the common Firestore errors', () {
      expect(friendlyWriteError(firestoreError('permission-denied')),
          "You don't have permission to make that change.");
      expect(friendlyWriteError(firestoreError('not-found')),
          'That item no longer exists. It may have been deleted.');
      expect(friendlyWriteError(firestoreError('unavailable')),
          "Couldn't reach the server. Please try again.");
    });

    test('anything else gets a general message', () {
      expect(friendlyWriteError(firestoreError('internal')),
          "Couldn't save your change. Please try again.");
      expect(friendlyWriteError(Exception('boom')),
          "Couldn't save your change. Please try again.");
    });
  });

  testWidgets('a rejected write shows a snackbar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => WriteErrorListener(child: child!),
        home: const Scaffold(body: Text('Page')),
      ),
    );

    WriteErrors.report(firestoreError('permission-denied'));
    await tester.pumpAndSettle();

    expect(find.text("You don't have permission to make that change."),
        findsOneWidget);
  });
}
