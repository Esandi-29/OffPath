import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/trip.dart';
import '../auth/auth_providers.dart';
import 'trip_format.dart';
import 'trip_providers.dart';
import 'trip_status_chip.dart';
import '../../core/widgets/circle_icon_button.dart';

/// My trips: upcoming trips (including ones happening now) as photo cards,
/// then past trips as compact rows. Opened from Profile.
class MyTripsScreen extends ConsumerWidget {
  const MyTripsScreen({super.key});

  void _newTrip(BuildContext context) => context.push('/trips/new');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);
    final scheme = Theme.of(context).colorScheme;
    final hasTrips = trips.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        // Round back button when opened from Profile; nothing when
        // there's no page to go back to.
        leading: context.canPop()
            ? CircleIconButton(
          icon: Icons.arrow_back,
          tooltip: 'Back',
          backgroundColor: scheme.surfaceContainerHighest,
          onPressed: () => context.pop(),
        )
            : null,
        title: const Text('My trips'),
      ),
      // The empty state has its own button, so the floating one only
      // shows once there are trips.
      floatingActionButton: hasTrips
          ? FloatingActionButton.extended(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        onPressed: () => _newTrip(context),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      )
          : null,
      body: trips.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load your trips",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(tripsProvider),
        ),
        data: (all) => all.isEmpty
            ? _EmptyTrips(onPlan: () => _newTrip(context))
            : _TripList(trips: all),
      ),
    );
  }
}

/// Splits the trips into Upcoming (soonest first) and Past (latest first).
class _TripList extends StatelessWidget {
  const _TripList({required this.trips});

  final List<Trip> trips;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final upcoming = trips
        .where((trip) => trip.statusOn(today) != TripStatus.past)
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final past = trips
        .where((trip) => trip.statusOn(today) == TripStatus.past)
        .toList()
      ..sort((a, b) => b.endDate.compareTo(a.endDate));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112), // room for the button
      children: [
        if (upcoming.isNotEmpty) ...[
          const SectionHeader(title: 'Upcoming'),
          const SizedBox(height: 8),
          for (final trip in upcoming)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _UpcomingTripCard(trip: trip, today: today),
            ),
        ],
        if (past.isNotEmpty) ...[
          const SectionHeader(title: 'Past'),
          const SizedBox(height: 8),
          for (final trip in past)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PastTripCard(trip: trip),
            ),
        ],
      ],
    );
  }
}

/// Large card: destination photo with a status chip, then the details.
/// Tapping it opens Trip details.
class _UpcomingTripCard extends StatelessWidget {
  const _UpcomingTripCard({required this.trip, required this.today});

  final Trip trip;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/trips/${trip.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkPhoto(url: trip.photoUrl),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: TripStatusChip(trip: trip, today: today),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _TripMenu(trip: trip, onPhoto: true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trip.title, style: text.titleLarge),
                  const SizedBox(height: 6),
                  _IconLine(icon: Icons.place_outlined, text: trip.place),
                  const SizedBox(height: 4),
                  _IconLine(
                    icon: Icons.calendar_today_outlined,
                    text: '${formatTripDates(trip.startDate, trip.endDate)}'
                        ' · ${formatDayCount(trip.dayCount)}',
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

/// Saves the "Did you go?" answer (offline-safe, like the other writes).
void _setVisited(WidgetRef ref, Trip trip, bool visited) {
  final uid = ref.read(authStateProvider).value?.uid;
  if (uid == null) return;
  ref.read(tripRepositoryProvider).setVisited(uid, trip.id, visited);
}

/// Compact row for a trip that has ended. Tapping it opens Trip details.
/// Until it's answered, it also asks "Did you go?" (mockup 05).
class _PastTripCard extends ConsumerWidget {
  const _PastTripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => context.push('/trips/${trip.id}'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 76,
                      height: 76,
                      child: NetworkPhoto(url: trip.photoUrl),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TripStatusChip(trip: trip, today: DateTime.now()),
                        const SizedBox(height: 6),
                        Text(
                          trip.title,
                          style: text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        _IconLine(
                          icon: Icons.place_outlined,
                          text: '${trip.place} · ${formatTripMonth(trip.startDate)}',
                        ),
                      ],
                    ),
                  ),
                  _TripMenu(trip: trip),
                ],
              ),
            ),
          ),
          // null = not answered yet. After Yes or No this row disappears
          // and the chip shows Visited or Past.
          if (trip.visited == null) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            Container(
              color: scheme.primary.withValues(alpha: 0.04),
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Did you go?', style: text.titleSmall),
                  ),
                  OutlinedButton(
                    onPressed: () => _setVisited(ref, trip, false),
                    child: const Text('No'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _setVisited(ref, trip, true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _TripAction { edit, markVisited, markNotVisited, delete }

/// The ⋮ menu on a trip card: Edit, Delete (with a confirmation) and, for
/// past trips, Mark as visited / not visited to change the answer.
class _TripMenu extends ConsumerWidget {
  const _TripMenu({required this.trip, this.onPhoto = false});

  final Trip trip;
  final bool onPhoto; // white circle so it shows on top of the photo

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('"${trip.title}" will be removed from My trips. '
            "This can't be undone."),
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
    if (delete != true) return; // cancelled, or tapped outside the dialog

    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    ref.read(tripRepositoryProvider).deleteTrip(uid, trip.id);
    messenger.showSnackBar(
      SnackBar(content: Text('"${trip.title}" deleted')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isPast = trip.statusOn(DateTime.now()) == TripStatus.past;
    return PopupMenuButton<_TripAction>(
      tooltip: 'Trip options',
      icon: Icon(
        Icons.more_vert,
        color: onPhoto ? Colors.black87 : scheme.onSurfaceVariant,
      ),
      style: onPhoto
          ? IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.9),
      )
          : null,
      onSelected: (action) {
        switch (action) {
          case _TripAction.edit:
            context.push('/trips/${trip.id}/edit');
          case _TripAction.markVisited:
            _setVisited(ref, trip, true);
          case _TripAction.markNotVisited:
            _setVisited(ref, trip, false);
          case _TripAction.delete:
            _confirmDelete(context, ref);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _TripAction.edit,
          child: ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text('Edit'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        if (isPast && trip.visited != true)
          const PopupMenuItem(
            value: _TripAction.markVisited,
            child: ListTile(
              leading: Icon(Icons.check_circle_outline),
              title: Text('Mark as visited'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        if (isPast && trip.visited == true)
          const PopupMenuItem(
            value: _TripAction.markNotVisited,
            child: ListTile(
              leading: Icon(Icons.remove_circle_outline),
              title: Text('Mark as not visited'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        const PopupMenuItem(
          value: _TripAction.delete,
          child: ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Delete'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

/// Small grey icon followed by one line of text.
class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Shown when the user has no trips yet.
class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips({required this.onPlan});

  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.primary.withValues(alpha: 0.12),
                child: Icon(Icons.map_outlined, size: 30, color: scheme.primary),
              ),
              const SizedBox(height: 16),
              Text('Plan your first trip',
                  style: text.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(
                'Pick a hidden gem and set dates.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onPlan,
                  icon: const Icon(Icons.add),
                  label: const Text('Plan a trip'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}