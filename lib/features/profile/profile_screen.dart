import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/write_errors.dart';
import '../../core/theme/offpath_colors.dart';
import '../../data/firebase_providers.dart';
import '../../data/seed/destination_seeder.dart';
import '../../data/seed/sample_trips.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_providers.dart';
import '../destination/destination_providers.dart';
import '../saved/saved_providers.dart';
import '../../core/data/categories.dart';
import '../interests/interests_providers.dart';
import '../interests/interests_sheet.dart';
import '../trips/trip_format.dart';
import '../trips/trip_providers.dart';
import 'edit_name_sheet.dart';
import 'profile_format.dart';

/// Profile hub: who you are, your numbers, and links to your trips,
/// editing your name and logging out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _seed(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final count = await ref.read(destinationSeederProvider).seed();
      messenger.showSnackBar(
        SnackBar(content: Text('Seeded $count destinations to Firestore.')),
      );
    } on FirebaseException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Seeding failed: ${e.code}')),
      );
    }
  }

  Future<void> _addSampleTrips(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    final destinations = await ref.read(destinationsProvider.future);
    final count = addSampleTrips(
      ref.read(tripRepositoryProvider),
      uid,
      destinations,
    );
    messenger.showSnackBar(
      SnackBar(content: Text('Added $count sample trips.')),
    );
  }

  /// Debug only: normal users may not write destinations (security rules),
  /// so this write is rejected by the server and the error snackbar shows.
  void _testWriteError(WidgetRef ref) {
    ref
        .read(firestoreProvider)
        .collection('destinations')
        .doc('write-error-test')
        .set({'name': 'Should be rejected'})
        .catchError(WriteErrors.report);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final trips = ref.watch(tripsProvider);
    final allTrips = trips.value ?? const [];
    final savedCount = ref.watch(savedItemsProvider).value?.length ?? 0;
    final interests = ref.watch(interestsProvider).value ?? const <String>[];
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final name = user?.displayName ?? '';

    void editName() => showEditNameSheet(context, name);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _ProfileCard(
            name: name.isEmpty ? 'Traveller' : name,
            email: user?.email ?? '',
            initials: initialsOf(name, user?.email ?? ''),
            onEdit: editName,
          ),
          const SizedBox(height: 12),

          // Numbers: worked out from the live lists, never stored.
          Row(
            children: [
              Expanded(
                child: _StatTile(value: allTrips.length, label: 'Trips'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  value: visitedPlaceCount(allTrips),
                  label: 'Visited',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(value: savedCount, label: 'Saved'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _Card(
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.map_outlined,
                  title: 'My trips',
                  subtitle: trips.when(
                    data: (all) => tripSummary(all, DateTime.now()),
                    loading: () => 'Loading…',
                    error: (error, stackTrace) => 'Your planned and past trips',
                  ),
                  onTap: () => context.push('/trips'),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
                _MenuRow(
                  icon: Icons.lightbulb_outline,
                  title: 'My suggestions',
                  subtitle: "Hidden gems you've shared",
                  onTap: () => context.push('/suggestions'),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
                _MenuRow(
                  icon: Icons.explore_outlined,
                  title: 'Travel interests',
                  subtitle: interests.isEmpty
                      ? 'Choose what you enjoy'
                      : categoryLabelsFor(interests).join(', '),
                  onTap: () => showInterestsSheet(context, interests),
                ),
                Divider(height: 1, color: scheme.outlineVariant),
                _MenuRow(
                  icon: Icons.manage_accounts_outlined,
                  title: 'Edit profile',
                  subtitle: 'Change your display name',
                  onTap: editName,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _Card(
            child: _MenuRow(
              icon: Icons.logout,
              title: 'Log out',
              colour: scheme.error,
              onTap: () => ref.read(authControllerProvider.notifier).signOut(),
            ),
          ),

          // Developer tools: only exist in debug builds, never in the release APK.
          if (kDebugMode) ...[
            const SizedBox(height: 40),
            Text('Developer', style: text.titleSmall),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _seed(context, ref),
              icon: const Icon(Icons.cloud_upload_outlined),
              label: const Text('Seed destinations (admin)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _addSampleTrips(context, ref),
              icon: const Icon(Icons.luggage_outlined),
              label: const Text('Add sample trips'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _testWriteError(ref),
              icon: const Icon(Icons.error_outline),
              label: const Text('Test a rejected write'),
            ),
          ],
        ],
      ),
    );
  }
}

/// White rounded card used for each block on the hub.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Initials avatar with a pencil badge, name and email.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.initials,
    required this.onEdit,
  });

  final String name;
  final String email;
  final String initials;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colours = context.offPath;

    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: onEdit, // tapping the photo edits the name too
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: colours.nature,
                    child: Text(
                      initials,
                      style: text.headlineSmall?.copyWith(
                        color: colours.onAccent, // dark text on bright fills
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Tooltip(
                    message: 'Edit name',
                    child: Material(
                      color: colours.hiddenGem,
                      shape: CircleBorder(
                        side: BorderSide(color: scheme.surface, width: 2),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onEdit,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.edit,
                            size: 16,
                            color: colours.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: text.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

/// One number with its label (Trips, Visited, Saved).
class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return _Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              '$value',
              style: text.headlineMedium?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon box + title (+ subtitle) + chevron. [colour] tints Log out pink.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.colour,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = colour ?? scheme.primary;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: tint),
      ),
      title: Text(
        title,
        style: colour == null ? null : TextStyle(color: colour),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: colour == null ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }
}
