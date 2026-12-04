import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/screen_choice.dart';
import '../../core/theme/offpath_colors.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../core/widgets/timeline_tile.dart';
import '../../data/models/activity.dart';
import '../../data/models/trip.dart';
import '../../data/seed/sample_trips.dart';
import '../auth/auth_providers.dart';
import '../destination/destination_providers.dart';
import '../trips/trip_format.dart';
import '../trips/trip_providers.dart';
import '../trips/trip_status_chip.dart';
import 'activity_format.dart';
import 'activity_providers.dart';
import 'add_activity_sheet.dart';

/// Trip details: photo header, trip notes, a chip per day and the
/// itinerary timeline for the selected day. Opened by tapping a trip card.
class TripDetailsScreen extends ConsumerWidget {
  const TripDetailsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripProvider(tripId));

    return trip.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load this trip",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(tripsProvider),
        ),
      ),
      data: (trip) => trip == null
          ? Scaffold(
              appBar: AppBar(),
              body: const MessageView(
                icon: Icons.luggage_outlined,
                title: 'Trip not found',
                message: 'It may have been deleted.',
              ),
            )
          : _TripDetailsView(trip: trip),
    );
  }
}

/// The day chip selected on Trip details, keyed by the day it starts on.
final _selectedDayProvider = NotifierProvider.autoDispose
    .family<ScreenChoice<int>, int, int>((startDay) => ScreenChoice(startDay));

class _TripDetailsView extends ConsumerStatefulWidget {
  const _TripDetailsView({required this.trip});

  final Trip trip;

  @override
  ConsumerState<_TripDetailsView> createState() => _TripDetailsViewState();
}

class _TripDetailsViewState extends ConsumerState<_TripDetailsView> {
  /// Start on today's day during the trip, otherwise on Day 1.
  int get _startDay {
    final trip = widget.trip;
    final today = DateTime.now();
    return trip.statusOn(today) == TripStatus.happeningNow
        ? 1 -
              trip.daysUntilStart(today) // e.g. started 2 days ago → Day 3
        : 1;
  }

  int get _selectedDay => ref.watch(_selectedDayProvider(_startDay));

  void _addActivity(int day) =>
      showAddActivitySheet(context, trip: widget.trip, day: day);

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final dayCount = trip.dayCount;
    // If the trip was shortened while a later day was selected.
    final day = _selectedDay.clamp(1, dayCount);
    final activities = ref.watch(activitiesProvider(trip.id));
    final dayActivities = activities.whenData(
      (all) => activitiesForDay(all, day, dayCount),
    );
    final hasActivities = dayActivities.value?.isNotEmpty ?? false;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: hasActivities
          ? FloatingActionButton.extended(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              onPressed: () => _addActivity(day),
              icon: const Icon(Icons.add),
              label: const Text('Add activity'),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          _Header(trip: trip),
          if (trip.notes.isNotEmpty)
            SliverToBoxAdapter(child: _NotesCard(notes: trip.notes)),
          SliverToBoxAdapter(
            child: _DayChips(
              trip: trip,
              selectedDay: day,
              onSelected: (selected) => ref
                  .read(_selectedDayProvider(_startDay).notifier)
                  .select(selected),
            ),
          ),
          ...dayActivities.when<List<Widget>>(
            loading: () => const [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            ],
            error: (error, stackTrace) => [
              SliverToBoxAdapter(
                child: MessageView(
                  icon: Icons.cloud_off_outlined,
                  title: "Couldn't load the itinerary",
                  message: 'Check your connection and try again.',
                  actionLabel: 'Try again',
                  onAction: () => ref.invalidate(activitiesProvider(trip.id)),
                ),
              ),
            ],
            data: (list) => list.isEmpty
                ? [
                    SliverToBoxAdapter(
                      child: _EmptyDay(onAdd: () => _addActivity(day)),
                    ),
                  ]
                : [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 16, 112),
                      sliver: SliverList.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) => TimelineTile(
                          timeLabel: formatActivityTime(list[index].minutes),
                          isFirst: index == 0,
                          isLast: index == list.length - 1,
                          child: _ActivityCard(
                            tripId: trip.id,
                            activity: list[index],
                          ),
                        ),
                      ),
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}

/// Photo header with back, edit and ⋮ (delete) buttons.
class _Header extends ConsumerWidget {
  const _Header({required this.trip});

  final Trip trip;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text(
          '"${trip.title}" and its itinerary will be removed. '
          "This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true || !context.mounted) return;

    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    context.pop(); // leave this screen first, then delete
    ref.read(tripRepositoryProvider).deleteTrip(uid, trip.id);
    messenger.showSnackBar(SnackBar(content: Text('"${trip.title}" deleted')));
  }

  // Debug only: fills the trip with example activities for testing.
  Future<void> _addSamples(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    final experiences = await ref
        .read(destinationRepositoryProvider)
        .watchExperiences(trip.destinationId)
        .first;
    final count = addSampleActivities(
      ref.read(activityRepositoryProvider),
      uid,
      trip,
      experiences,
    );
    messenger.showSnackBar(
      SnackBar(content: Text('Added $count sample activities.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    return SliverAppBar(
      pinned: true,
      expandedHeight: 240,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: _CircleButton(
        icon: Icons.arrow_back,
        tooltip: 'Back',
        onPressed: () => context.pop(),
      ),
      actions: [
        _CircleButton(
          icon: Icons.edit_outlined,
          tooltip: 'Edit trip',
          onPressed: () => context.push('/trips/${trip.id}/edit'),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.45),
            ),
            onSelected: (value) {
              if (value == 'delete') _confirmDelete(context, ref);
              if (value == 'samples') _addSamples(context, ref);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Delete trip'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              if (kDebugMode)
                const PopupMenuItem(
                  value: 'samples',
                  child: ListTile(
                    leading: Icon(Icons.science_outlined),
                    title: Text('Add sample activities'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
            ],
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            NetworkPhoto(url: trip.photoUrl),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0xB3000000),
                  ],
                  stops: [0, 0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TripStatusChip(trip: trip, today: DateTime.now()),
                  const SizedBox(height: 10),
                  Text(
                    trip.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${trip.place} · '
                    '${formatTripDates(trip.startDate, trip.endDate)}',
                    style: text.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// White icon on a dark circle: readable on the photo and the plain bar.
class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: Colors.black.withValues(alpha: 0.45),
          foregroundColor: Colors.white,
        ),
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }
}

/// "Trip notes" card under the header.
class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lime = context.offPath.adventure;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: lime.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.sticky_note_2_outlined,
                color: scheme.onSurface,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trip notes',
                    style: text.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(notes, style: text.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal row of "Day 1 · 12 Mar" chips; the selected one is purple.
class _DayChips extends StatelessWidget {
  const _DayChips({
    required this.trip,
    required this.selectedDay,
    required this.onSelected,
  });

  final Trip trip;
  final int selectedDay;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        itemCount: trip.dayCount,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final day = index + 1;
          final selected = day == selectedDay;
          return Material(
            color: selected ? scheme.primary : scheme.surface,
            shape: StadiumBorder(
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onSelected(day),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    formatDayChip(trip.startDate, day),
                    style: text.labelLarge?.copyWith(
                      color: selected ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// One activity on the timeline: thumbnail (if from an experience),
/// title, and the note or "No time set".
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.tripId, required this.activity});

  final String tripId;
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final subtitle = activity.note.isNotEmpty
        ? activity.note
        : (activity.hasTime ? null : 'No time set');

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Tap to edit (Delete is inside the edit form).
        onTap: () =>
            context.push('/trips/$tripId/activities/${activity.id}/edit'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            // Long notes make the card taller; keep the photo at the top
            // next to the title instead of floating in the middle.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (activity.photoUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: NetworkPhoto(url: activity.photoUrl),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title, style: text.titleMedium),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontStyle: activity.note.isEmpty
                              ? FontStyle.italic
                              : FontStyle.normal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the selected day has no activities.
class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lime = context.offPath.adventure;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: lime.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: lime.withValues(alpha: 0.7), width: 1.5),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: lime.withValues(alpha: 0.25),
              child: Icon(
                Icons.event_note_outlined,
                color: scheme.onSurface,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Nothing planned for this day',
              style: text.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Add an experience or your own plan.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add activity'),
            ),
          ],
        ),
      ),
    );
  }
}
