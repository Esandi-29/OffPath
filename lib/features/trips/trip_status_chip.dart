import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../data/models/trip.dart';
import 'trip_format.dart';

/// Pill showing where a trip is in time: "In 23 days" (yellow),
/// "Happening now" (green), "Past" (grey) or "Visited" (green).
/// Used on the My trips cards and the Trip details header.
class TripStatusChip extends StatelessWidget {
  const TripStatusChip({super.key, required this.trip, required this.today});

  final Trip trip;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final colors = context.offPath;
    final scheme = Theme.of(context).colorScheme;

    final (background, foreground, icon, words) =
    switch (trip.statusOn(today)) {
      TripStatus.upcoming => (
      colors.hiddenGem,
      colors.onAccent,
      Icons.schedule,
      formatCountdown(trip.daysUntilStart(today)),
      ),
      TripStatus.happeningNow => (
      colors.success,
      colors.onAccent,
      Icons.luggage_outlined,
      'Happening now',
      ),
      TripStatus.past when trip.visited == true =>
      (colors.success, colors.onAccent, Icons.check, 'Visited'),
      TripStatus.past => (
      scheme.surfaceContainerHighest,
      scheme.onSurfaceVariant,
      Icons.history,
      'Past',
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            words,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}