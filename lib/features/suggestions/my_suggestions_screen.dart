import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../core/utils/screen_choice.dart';
import '../../core/widgets/category_chip.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../data/models/suggestion.dart';
import 'suggestion_providers.dart';
import 'suggestion_style.dart';

/// Status filter chosen on My suggestions (null = All).
final _filterProvider =
    NotifierProvider.autoDispose<
      ScreenChoice<SuggestionStatus?>,
      SuggestionStatus?
    >(() => ScreenChoice(null));

/// Profile → My suggestions: every hidden gem the user has sent, newest
/// first, filtered by status (mockups 17 and 18).
class MySuggestionsScreen extends ConsumerStatefulWidget {
  const MySuggestionsScreen({super.key});

  @override
  ConsumerState<MySuggestionsScreen> createState() =>
      _MySuggestionsScreenState();
}

class _MySuggestionsScreenState extends ConsumerState<MySuggestionsScreen> {
  SuggestionStatus? get _filter => ref.watch(_filterProvider); // null = All

  void _suggest() => context.push('/suggestions/new');

  @override
  Widget build(BuildContext context) {
    final suggestions = ref.watch(suggestionsProvider);
    final scheme = Theme.of(context).colorScheme;
    final hasAny = suggestions.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        leading: CircleIconButton(
          icon: Icons.arrow_back,
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: const Text('My suggestions'),
      ),
      // The empty state has its own button, so this one only shows once
      // there's something in the list.
      floatingActionButton: hasAny
          ? FloatingActionButton.extended(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              onPressed: _suggest,
              icon: const Icon(Icons.add),
              label: const Text('Suggest a gem'),
            )
          : null,
      body: suggestions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load your suggestions",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(suggestionsProvider),
        ),
        data: (all) =>
            all.isEmpty ? _EmptySuggestions(onSuggest: _suggest) : _list(all),
      ),
    );
  }

  Widget _list(List<Suggestion> all) {
    int count(SuggestionStatus status) =>
        all.where((s) => s.status == status).length;
    final shown = _filter == null
        ? all
        : all.where((s) => s.status == _filter).toList();

    Widget chip(SuggestionStatus? status, String label, int n) => CategoryChip(
      label: '$label $n',
      categoryId: 'all', // brand purple when selected
      selected: _filter == status,
      onTap: () => ref.read(_filterProvider.notifier).select(status),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), // room for the button
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip(null, 'All', all.length),
            chip(
              SuggestionStatus.pending,
              'Pending',
              count(SuggestionStatus.pending),
            ),
            chip(
              SuggestionStatus.added,
              'Added',
              count(SuggestionStatus.added),
            ),
            chip(
              SuggestionStatus.notAdded,
              'Not added',
              count(SuggestionStatus.notAdded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: MessageView(
              icon: Icons.filter_list_off,
              title: 'Nothing here',
              message: 'No suggestions with this status yet.',
            ),
          )
        else
          for (final suggestion in shown) ...[
            _SuggestionRow(
              key: ValueKey(suggestion.id),
              suggestion: suggestion,
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

/// One suggestion: category tile (or photo), name, place and status.
class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({super.key, required this.suggestion});

  final Suggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sent = suggestion.sentAt;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/suggestions/${suggestion.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: suggestion.hasPhoto
                      ? NetworkPhoto(url: suggestion.photoLink)
                      : CategoryTile(category: suggestion.category),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.placeName,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${suggestion.country} · ${suggestion.categoryLabel}',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (sent != null)
                      Text(
                        'Sent ${DateFormat('d MMM y').format(sent)}',
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SuggestionStatusChip(status: suggestion.status),
            ],
          ),
        ),
      ),
    );
  }
}

/// No suggestions yet: yellow lightbulb and an invitation (mockup 18).
class _EmptySuggestions extends StatelessWidget {
  const _EmptySuggestions({required this.onSuggest});

  final VoidCallback onSuggest;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final yellow = context.offPath.hiddenGem;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: yellow.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lightbulb_outline,
                size: 44,
                color: context.offPath.onAccent,
              ),
            ),
            const SizedBox(height: 20),
            Text('Share a hidden gem', style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              "Know a quiet place travellers miss? Suggest it and we'll "
              'review it.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onSuggest,
              icon: const Icon(Icons.add),
              label: const Text('Suggest a gem'),
            ),
          ],
        ),
      ),
    );
  }
}
