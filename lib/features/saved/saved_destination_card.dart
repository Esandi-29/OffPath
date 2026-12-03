import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/destination_card.dart';
import '../../data/models/destination.dart';
import '../../data/models/saved_item.dart';
import 'saved_providers.dart';

/// DestinationCard with a working save heart. Used on Discover and Explore,
/// so the plain card widget stays free of Firestore and Riverpod.
class SavedDestinationCard extends ConsumerWidget {
  const SavedDestinationCard({
    super.key,
    required this.destination,
    this.onTap,
    this.showHiddenGemBadge = false,
    this.height = 200,
    this.topLeft,
  });

  final Destination destination;
  final VoidCallback? onTap;
  final bool showHiddenGemBadge;
  final double height;
  final Widget? topLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = SavedItem.idFor(destination.id);
    final saved = ref.watch(savedIdsProvider.select((ids) => ids.contains(id)));

    return DestinationCard(
      name: destination.name,
      country: destination.country,
      imageUrl: destination.photo.url,
      height: height,
      showHiddenGemBadge: showHiddenGemBadge,
      topLeft: topLeft,
      onTap: onTap,
      isSaved: saved,
      onSaveToggle: () =>
          toggleSaved(ref, SavedItem.fromDestination(destination)),
    );
  }
}