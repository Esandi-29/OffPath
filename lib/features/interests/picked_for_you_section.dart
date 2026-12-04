import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/categories.dart';
import '../../core/utils/screen_choice.dart';
import '../../core/theme/offpath_colors.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/section_header.dart';
import '../saved/saved_destination_card.dart';
import 'interest_chip.dart';
import 'interests_providers.dart';
import 'picked_for_you.dart';

/// Top of Discover: "Picked for you" when the user has interests
/// (mockup 22), or the "What do you love?" card when they don't (23).
class PickedForYouSection extends ConsumerWidget {
  const PickedForYouSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interests = ref.watch(interestsProvider);

    // Show nothing while loading, so the first-time card doesn't flash.
    return interests.when(
      loading: () => const SizedBox.shrink(),
      error: (error, stackTrace) => const SizedBox.shrink(),
      data: (chosen) => chosen.isEmpty
          ? const _FirstTimeCard()
          : _PicksRow(interests: chosen),
    );
  }
}

class _PicksRow extends ConsumerWidget {
  const _PicksRow({required this.interests});

  final List<String> interests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picks = ref.watch(pickedForYouProvider).value ?? const [];
    // e.g. every match already visited: just leave the section out.
    if (picks.isEmpty) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    const side = EdgeInsets.symmetric(horizontal: 16);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: side,
            child: SectionHeader(title: 'Picked for you'),
          ),
          Padding(
            padding: side,
            child: Text(
              'Because you like '
              '${joinWithAnd(categoryLabelsFor(interests))}',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 260,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: side,
              itemCount: picks.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final destination = picks[index];
                return SizedBox(
                  width: 220,
                  child: SavedDestinationCard(
                    destination: destination,
                    height: 260,
                    onTap: () => context.push('/destination/${destination.id}'),
                    topLeft: _Tags(
                      categories: matchingCategories(destination, interests),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Small coloured category tags on a picked card ("why it was picked").
class _Tags extends StatelessWidget {
  const _Tags({required this.categories});

  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final category in categories)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: categoryColor(context, category),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              categoryLabels[category] ?? category,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: context.offPath.onAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// Interests ticked on the first-time card, before they are saved.
final _chosenProvider =
    NotifierProvider.autoDispose<ScreenChoice<List<String>>, List<String>>(
      () => ScreenChoice(const []),
    );

/// First-time card: pick interests right here on Discover (mockup 23).
class _FirstTimeCard extends ConsumerStatefulWidget {
  const _FirstTimeCard();

  @override
  ConsumerState<_FirstTimeCard> createState() => _FirstTimeCardState();
}

class _FirstTimeCardState extends ConsumerState<_FirstTimeCard> {
  @override
  Widget build(BuildContext context) {
    final chosen = ref.watch(_chosenProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final colours = context.offPath;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colours.hiddenGem.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome, color: colours.onAccent),
            ),
            const SizedBox(height: 16),
            Text('What do you love?', style: text.titleLarge),
            const SizedBox(height: 6),
            Text(
              "Pick a few and we'll suggest hidden gems for you.",
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            InterestPicker(
              selected: chosen.toSet(),
              onChanged: (list) =>
                  ref.read(_chosenProvider.notifier).select(list),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                // Saving makes interestsProvider update, which swaps this
                // card for the Picked for you row.
                onPressed: chosen.isEmpty
                    ? null
                    : () => saveInterests(ref, chosen),
                child: const Text('Show my picks'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
