import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/connectivity_providers.dart';
import '../theme/offpath_colors.dart';

enum _BannerState { hidden, offline, syncing, synced }

/// Wraps the whole app (MaterialApp.router's builder) and shows a slim strip
/// at the top: "You're offline" while there's no network, then
/// "Back online · syncing…" → "All changes synced" before hiding.
class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  _BannerState _state = _BannerState.hidden;
  Timer? _hideTimer;
  int _attempt = 0; // ignores a sync that finishes after going offline again

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onConnectionChanged(bool online) {
    _hideTimer?.cancel();
    if (!online) {
      _attempt++;
      setState(() => _state = _BannerState.offline);
      return;
    }
    // Only show the sync messages if we were offline before.
    if (_state == _BannerState.offline) _startSync();
  }

  Future<void> _startSync() async {
    final attempt = ++_attempt;
    setState(() => _state = _BannerState.syncing);
    try {
      await ref.read(waitForSyncProvider)();
    } catch (_) {
      // e.g. signed out meanwhile: nothing left to sync for this user.
    }
    if (!mounted || attempt != _attempt) return;
    setState(() => _state = _BannerState.synced);
    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _state = _BannerState.hidden);
    });
  }

  @override
  Widget build(BuildContext context) {
    // React to every change of connection (not just rebuild).
    ref.listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
      final online = next.value;
      if (online != null) _onConnectionChanged(online);
    });

    final showing = _state != _BannerState.hidden;

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: showing ? _Strip(state: _state) : const SizedBox(width: double.infinity),
        ),
        Expanded(
          // While the strip is showing it sits under the status bar, so the
          // screen below doesn't need its own status-bar gap.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: showing,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

/// The coloured strip itself.
class _Strip extends StatelessWidget {
  const _Strip({required this.state});

  final _BannerState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colours = context.offPath;

    final (background, foreground, icon, words) = switch (state) {
      _BannerState.offline => (
          scheme.inverseSurface, // dark ink in light mode
          scheme.onInverseSurface,
          Icons.cloud_off_outlined,
          "You're offline · changes will sync later",
        ),
      _BannerState.syncing => (
          colours.success,
          colours.onAccent,
          Icons.sync,
          'Back online · syncing…',
        ),
      _ => (
          colours.success,
          colours.onAccent,
          Icons.check_circle_outline,
          'All changes synced',
        ),
    };

    return Semantics(
      liveRegion: true, // screen readers announce the change
      child: Material(
        color: background,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    words,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
