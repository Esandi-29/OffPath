import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_providers.dart';

/// What the offline banner shows.
enum SyncBanner { hidden, offline, syncing, synced }

/// ViewModel for the offline banner. Turns connection changes into
/// offline → syncing → synced → hidden, so the banner widget only draws.
class SyncBannerNotifier extends Notifier<SyncBanner> {
  Timer? _hideTimer;
  int _attempt = 0; // ignores a sync that finishes after going offline again

  @override
  SyncBanner build() {
    ref.onDispose(() => _hideTimer?.cancel());
    // React to every change of connection.
    ref.listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
      final online = next.value;
      if (online != null) _onConnectionChanged(online);
    });
    return SyncBanner.hidden;
  }

  void _onConnectionChanged(bool online) {
    _hideTimer?.cancel();
    if (!online) {
      _attempt++;
      state = SyncBanner.offline;
      return;
    }
    // Only show the sync messages if we were offline before.
    if (state == SyncBanner.offline) _startSync();
  }

  Future<void> _startSync() async {
    final attempt = ++_attempt;
    state = SyncBanner.syncing;
    try {
      // Completes once Firestore has sent every queued offline write.
      await ref.read(waitForSyncProvider)();
    } catch (_) {
      // e.g. signed out meanwhile: nothing left to sync for this user.
    }
    if (!ref.mounted || attempt != _attempt) return;
    state = SyncBanner.synced;
    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (ref.mounted) state = SyncBanner.hidden;
    });
  }
}

/// App-wide (not autoDispose): the banner is on screen for the whole run.
final syncBannerProvider =
NotifierProvider<SyncBannerNotifier, SyncBanner>(SyncBannerNotifier.new);