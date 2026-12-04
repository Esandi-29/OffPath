import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../core/utils/screen_choice.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../data/models/saved_item.dart';
import '../auth/auth_providers.dart';
import 'saved_providers.dart';

enum _SavedFilter { all, destinations, experiences }

/// Filter chip chosen on Saved.
final _filterProvider =
    NotifierProvider.autoDispose<ScreenChoice<_SavedFilter>, _SavedFilter>(
      () => ScreenChoice(_SavedFilter.all),
    );

/// Saved tab: everything the user has hearted, newest first, with
/// All / Destinations / Experiences filters. Unsaving offers Undo.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  _SavedFilter get _filter => ref.watch(_filterProvider);

  void _open(SavedItem item) {
    // Experiences open their destination on the Experiences tab.
    final tab = item.isDestination ? '' : '?tab=experiences';
    context.push('/destination/${item.destinationId}$tab');
  }

  void _unsave(SavedItem item) {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    final repository = ref.read(savedRepositoryProvider);
    repository.remove(uid, item.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed from Saved'),
          behavior: SnackBarBehavior.floating,
          persist: false, // still disappears after a few seconds
          action: SnackBarAction(
            label: 'Undo',
            // Puts back the SAME item (same savedAt), so it returns
            // to the same place in the list.
            onPressed: () => repository.save(uid, item),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(savedItemsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: saved.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load your saved places",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(savedItemsProvider),
        ),
        data: (items) =>
            items.isEmpty ? const _EmptySaved() : _buildList(items),
      ),
    );
  }

  Widget _buildList(List<SavedItem> items) {
    final destinations = items.where((item) => item.isDestination).toList();
    final experiences = items.where((item) => !item.isDestination).toList();
    final shown = switch (_filter) {
      _SavedFilter.all => items,
      _SavedFilter.destinations => destinations,
      _SavedFilter.experiences => experiences,
    };

    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _chip(_SavedFilter.all, 'All', items.length),
              const SizedBox(width: 8),
              _chip(
                _SavedFilter.destinations,
                'Destinations',
                destinations.length,
              ),
              const SizedBox(width: 8),
              _chip(
                _SavedFilter.experiences,
                'Experiences',
                experiences.length,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: shown.isEmpty
              ? MessageView(
                  icon: _filter == _SavedFilter.destinations
                      ? Icons.place_outlined
                      : Icons.explore_outlined,
                  title: _filter == _SavedFilter.destinations
                      ? 'No saved destinations yet'
                      : 'No saved experiences yet',
                  message: _filter == _SavedFilter.destinations
                      ? 'Tap the heart on a destination card to keep it here.'
                      : "Open a destination's Experiences tab and tap a heart.",
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: shown.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = shown[index];
                    return _SavedRow(
                      key: ValueKey(item.id),
                      item: item,
                      onTap: () => _open(item),
                      onUnsave: () => _unsave(item),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(_SavedFilter filter, String label, int count) => CategoryChip(
    label: '$label ($count)',
    categoryId: 'all', // brand purple when selected
    selected: _filter == filter,
    onTap: () => ref.read(_filterProvider.notifier).select(filter),
  );
}

/// One saved item: thumbnail, title, type + place, pink heart.
class _SavedRow extends StatelessWidget {
  const _SavedRow({
    super.key,
    required this.item,
    required this.onTap,
    required this.onUnsave,
  });

  final SavedItem item;
  final VoidCallback onTap;
  final VoidCallback onUnsave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final quiet = scheme.onSurfaceVariant;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: NetworkPhoto(url: item.imageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          item.isDestination
                              ? Icons.place_outlined
                              : Icons.explore_outlined,
                          size: 16,
                          color: quiet,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.isDestination
                                ? 'Destination · ${item.subtitle}'
                                : 'Experience · ${item.subtitle}',
                            style: text.bodySmall?.copyWith(color: quiet),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove from saved',
                onPressed: onUnsave,
                icon: Icon(Icons.favorite, color: context.offPath.favourite),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nothing saved at all: pink heart, short hint and a way to Explore.
class _EmptySaved extends StatelessWidget {
  const _EmptySaved();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pink = context.offPath.favourite;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: pink.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.favorite, size: 44, color: pink),
            ),
            const SizedBox(height: 20),
            Text('Nothing saved yet', style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap the heart on any hidden gem to keep it here.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/explore'),
              child: const Text('Explore hidden gems'),
            ),
          ],
        ),
      ),
    );
  }
}
