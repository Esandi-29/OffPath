import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/sync_banner.dart';
import '../theme/offpath_colors.dart';

/// Wraps the whole app (MaterialApp.router's builder) and shows a slim strip
/// at the top: "You're offline" while there's no network, then
/// "Back online · syncing…" → "All changes synced" before hiding.
/// It only draws: the decisions are made in SyncBannerNotifier.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(syncBannerProvider);
    final showing = banner != SyncBanner.hidden;

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: showing
              ? _Strip(state: banner)
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          // While the strip is showing it sits under the status bar, so the
          // screen below doesn't need its own status-bar gap.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: showing,
            child: child,
          ),
        ),
      ],
    );
  }
}

/// The coloured strip itself.
class _Strip extends StatelessWidget {
  const _Strip({required this.state});

  final SyncBanner state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colours = context.offPath;

    final (background, foreground, icon, words) = switch (state) {
      SyncBanner.offline => (
        scheme.inverseSurface, // dark ink in light mode
        scheme.onInverseSurface,
        Icons.cloud_off_outlined,
        "You're offline · changes will sync later",
      ),
      SyncBanner.syncing => (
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
