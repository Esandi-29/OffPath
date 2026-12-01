import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firebase_providers.dart';

/// True while the device has a network (Wi-Fi, mobile data, ethernet…),
/// false in airplane mode or with no signal. Live: changes as it changes.
/// Tests replace this with their own stream.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  yield _hasNetwork(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_hasNetwork);
});

bool _hasNetwork(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);

/// Completes once Firestore has sent every queued (offline) write to the
/// server and the server has accepted them. Used for "All changes synced".
final waitForSyncProvider = Provider<Future<void> Function()>(
  (ref) => () => ref.read(firestoreProvider).waitForPendingWrites(),
);
