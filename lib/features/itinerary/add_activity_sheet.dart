import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../data/models/trip.dart';
import 'activity_format.dart';

/// Opens the "Add to Day N" bottom sheet with its two choices:
/// pick one of the destination's experiences, or write a custom activity.
Future<void> showAddActivitySheet(
    BuildContext context, {
      required Trip trip,
      required int day,
    }) {
  // Read the router now: the sheet's own context is gone once it closes.
  final router = GoRouter.of(context);

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final text = Theme.of(sheetContext).textTheme;
      final lime = sheetContext.offPath.adventure;

      void open(String location) {
        Navigator.pop(sheetContext); // close the sheet first
        router.push(location);
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add to Day $day', style: text.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '${formatDayLong(trip.startDate, day)} · ${trip.title}',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              _SheetOption(
                icon: Icons.explore_outlined,
                tint: scheme.primary,
                title: 'From experiences',
                subtitle: 'Things to do in ${trip.destinationName}',
                onTap: () => open('/trips/${trip.id}/experiences?day=$day'),
              ),
              const Divider(height: 1),
              _SheetOption(
                icon: Icons.edit_note,
                tint: lime,
                title: 'Custom activity',
                subtitle: 'Transport, meals, anything',
                onTap: () => open('/trips/${trip.id}/activities/new?day=$day'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// One row in the sheet: tinted icon square, title, subtitle, chevron.
class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: scheme.onSurface),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}