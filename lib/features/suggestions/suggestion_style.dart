import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../core/widgets/category_chip.dart';
import '../../data/models/suggestion.dart';

/// The icon for each category (tree, museum, noodle bowl, hiker).
IconData categoryIcon(String category) => switch (category) {
  'culture' => Icons.account_balance_outlined,
  'food' => Icons.ramen_dining_outlined,
  'adventure' => Icons.hiking,
  _ => Icons.park_outlined,
};

/// Coloured square with the category icon, used when there's no photo.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, this.iconSize = 28});

  final String category;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: categoryColor(context, category),
      child: Center(
        child: Icon(
          categoryIcon(category),
          size: iconSize,
          color: context.offPath.onAccent, // dark icon on a bright fill
        ),
      ),
    );
  }
}

/// Pending (yellow), Added (green) or Not added (grey).
class SuggestionStatusChip extends StatelessWidget {
  const SuggestionStatusChip({super.key, required this.status});

  final SuggestionStatus status;

  @override
  Widget build(BuildContext context) {
    final colours = context.offPath;
    final scheme = Theme.of(context).colorScheme;

    final (background, foreground, icon, label) = switch (status) {
      SuggestionStatus.pending =>
      (colours.hiddenGem, colours.onAccent, Icons.schedule, 'Pending'),
      SuggestionStatus.added =>
      (colours.success, colours.onAccent, Icons.check, 'Added'),
      SuggestionStatus.notAdded => (
      scheme.surfaceContainerHighest,
      scheme.onSurfaceVariant,
      null,
      'Not added',
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A category choice on the form: outlined, or filled with its colour
/// (and its icon) when selected.
class CategoryPickChip extends StatelessWidget {
  const CategoryPickChip({
    super.key,
    required this.category,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String category;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = categoryColor(context, category);
    final foreground = selected ? context.offPath.onAccent : scheme.onSurface;

    return Material(
      color: selected ? fill : scheme.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? fill : scheme.outlineVariant),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(categoryIcon(category), size: 18, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round back or close button, as in the mockups.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
        ),
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }
}