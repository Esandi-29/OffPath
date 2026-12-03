import 'package:material_ui/material_ui.dart';

import '../../core/data/categories.dart';
import '../../core/theme/offpath_colors.dart';
import '../../core/widgets/category_chip.dart';
import '../suggestions/suggestion_style.dart';

/// One interest: outlined with its category icon, or filled with its
/// colour and a tick when chosen (mockups 23 and 24a).
class InterestChip extends StatelessWidget {
  const InterestChip({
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
              Icon(selected ? Icons.check : categoryIcon(category),
                  size: 18, color: foreground),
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

/// The four interest chips. Tapping one turns it on or off; [onChanged]
/// gets the new choice, always in display order.
class InterestPicker extends StatelessWidget {
  const InterestPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<String> selected;
  final ValueChanged<List<String>> onChanged;

  void _toggle(String category) {
    final next = {...selected};
    if (!next.remove(category)) next.add(category);
    onChanged([
      for (final id in categoryLabels.keys)
        if (next.contains(id)) id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in categoryLabels.entries)
          InterestChip(
            category: entry.key,
            label: entry.value,
            selected: selected.contains(entry.key),
            onTap: () => _toggle(entry.key),
          ),
      ],
    );
  }
}