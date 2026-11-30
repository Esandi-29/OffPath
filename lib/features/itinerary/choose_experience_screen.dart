import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../data/models/experience.dart';
import '../destination/destination_providers.dart';
import 'activity_providers.dart';

/// Lists the trip destination's experiences. Picking one opens the
/// activity form with the title and photo filled in.
class ChooseExperienceScreen extends ConsumerWidget {
  const ChooseExperienceScreen({
    super.key,
    required this.tripId,
    required this.day,
  });

  final String tripId;
  final int day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripProvider(tripId)).value;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final experiences = ref.watch(experiencesProvider(trip.destinationId));

    return Scaffold(
      appBar: AppBar(title: const Text('Choose an experience')),
      body: experiences.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load experiences",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () =>
              ref.invalidate(experiencesProvider(trip.destinationId)),
        ),
        data: (list) => list.isEmpty
            ? const MessageView(
          icon: Icons.hiking,
          title: 'No experiences here yet',
          message: 'Add a custom activity instead.',
        )
            : ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              child: Text(
                '${trip.destinationName} · adding to Day $day',
                style: text.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            for (final experience in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ExperienceRow(
                  experience: experience,
                  // Replace this screen with the form, so saving
                  // goes straight back to Trip details.
                  onTap: () => context.pushReplacement(
                    '/trips/$tripId/activities/new'
                        '?day=$day&experience=${experience.id}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Card: photo, title, category pill and duration.
class _ExperienceRow extends StatelessWidget {
  const _ExperienceRow({required this.experience, required this.onTap});

  final Experience experience;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final category = experience.category;
    final label = category.isEmpty
        ? ''
        : category[0].toUpperCase() + category.substring(1);

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: NetworkPhoto(url: experience.photo.url),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(experience.title, style: text.titleMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: categoryColor(context, category),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            label,
                            style: text.labelMedium?.copyWith(
                              color: context.offPath.onAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.schedule,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            experience.duration,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}