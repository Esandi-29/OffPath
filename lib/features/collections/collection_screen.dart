import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/collections.dart';
import '../../core/widgets/message_view.dart';
import '../destination/destination_providers.dart';
import '../saved/saved_destination_card.dart';
import '../suggestions/suggestion_style.dart';

/// One curated collection: header with its icon and description, then
/// every destination tagged with it (opened from the tiles on Discover).
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key, required this.collectionId});

  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = collectionById(collectionId);
    final destinations = ref.watch(destinationsProvider);

    final appBar = AppBar(
      leading: CircleIconButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onPressed: () => context.pop(),
      ),
    );

    if (collection == null) {
      return Scaffold(
        appBar: appBar,
        body: const MessageView(
          icon: Icons.collections_bookmark_outlined,
          title: 'Collection not found',
          message: 'It may have been removed.',
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: destinations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load this collection",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(destinationsProvider),
        ),
        data: (all) {
          // Same list Discover uses, filtered here: no extra Firestore query.
          final inCollection =
          all.where((d) => d.collections.contains(collection.id)).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              _Header(collection: collection, count: inCollection.length),
              const SizedBox(height: 16),
              if (inCollection.isEmpty)
                const MessageView(
                  icon: Icons.travel_explore,
                  title: 'Nothing here yet',
                  message: 'New hidden gems will be added soon.',
                )
              else
                for (final destination in inCollection)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SavedDestinationCard(
                      destination: destination,
                      onTap: () =>
                          context.push('/destination/${destination.id}'),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Pale purple header: icon, name, the user's description and a count.
class _Header extends StatelessWidget {
  const _Header({required this.collection, required this.count});

  final CollectionInfo collection;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: scheme.primary,
            child: Icon(collection.icon, color: scheme.onPrimary),
          ),
          const SizedBox(height: 14),
          Text(collection.label, style: text.headlineSmall),
          const SizedBox(height: 6),
          Text(collection.description,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 10),
          Text(
            count == 1 ? '1 hidden gem' : '$count hidden gems',
            style: text.labelLarge?.copyWith(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}