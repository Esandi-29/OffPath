import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/offpath_colors.dart';
import '../../data/models/saved_item.dart';
import 'saved_providers.dart';

/// Round heart button that saves or unsaves [item].
/// [onDark]: dark see-through circle, like the back button (Details header).
/// Otherwise: white circle, like the heart on destination cards.
class SaveHeartButton extends ConsumerWidget {
  const SaveHeartButton({super.key, required this.item, this.onDark = false});

  final SavedItem item;
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // select: this button rebuilds only when THIS item's saved state changes.
    final saved =
    ref.watch(savedIdsProvider.select((ids) => ids.contains(item.id)));
    final idleColour = onDark ? Colors.white : AppPalette.ink;

    return IconButton.filled(
      tooltip: saved ? 'Remove from saved' : 'Save',
      style: IconButton.styleFrom(
        backgroundColor: onDark
            ? Colors.black.withValues(alpha: 0.45)
            : Colors.white.withValues(alpha: 0.85),
      ),
      onPressed: () => toggleSaved(ref, item),
      icon: Icon(
        saved ? Icons.favorite : Icons.favorite_border,
        color: saved ? context.offPath.favourite : idleColour,
      ),
    );
  }
}