import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offpath/core/network/connectivity_providers.dart';
import 'package:offpath/core/theme/app_theme.dart';
import 'package:offpath/core/widgets/offline_banner.dart';

void main() {
  testWidgets('banner shows offline, then synced, then hides', (tester) async {
    final connection = StreamController<bool>();
    final sync = Completer<void>(); // we decide when "the server" confirms

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith((ref) => connection.stream),
          waitForSyncProvider.overrideWithValue(() => sync.future),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const OfflineBanner(child: Scaffold(body: Text('Page'))),
        ),
      ),
    );

    // Online at the start: no strip.
    connection.add(true);
    await tester.pump();
    expect(find.textContaining('offline'), findsNothing);

    // Connection lost.
    connection.add(false);
    await tester.pumpAndSettle();
    expect(find.text("You're offline · changes will sync later"),
        findsOneWidget);
    expect(find.text('Page'), findsOneWidget); // the app still works

    // Connection back: syncing until Firestore confirms.
    connection.add(true);
    await tester.pumpAndSettle();
    expect(find.text('Back online · syncing…'), findsOneWidget);

    sync.complete();
    await tester.pumpAndSettle();
    expect(find.text('All changes synced'), findsOneWidget);

    // Hides by itself after 2 seconds.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('All changes synced'), findsNothing);

    await connection.close();
  });
}
