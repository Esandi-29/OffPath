import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/offpath_colors.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../data/models/suggestion.dart';
import '../auth/auth_providers.dart';
import 'suggestion_providers.dart';
import 'suggestion_style.dart';

/// One suggestion in full, with its status and the team's note
/// (mockups 20 and 21). Edit only while pending; delete any time.
class SuggestionDetailsScreen extends ConsumerWidget {
  const SuggestionDetailsScreen({super.key, required this.suggestionId});

  final String suggestionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestion = ref.watch(suggestionProvider(suggestionId));

    return suggestion.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: Icons.cloud_off_outlined,
          title: "Couldn't load this suggestion",
          message: 'Check your connection and try again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(suggestionsProvider),
        ),
      ),
      data: (suggestion) => suggestion == null
          ? Scaffold(
        appBar: AppBar(),
        body: const MessageView(
          icon: Icons.lightbulb_outline,
          title: 'Suggestion not found',
          message: 'It may have been deleted.',
        ),
      )
          : _DetailsView(suggestion: suggestion),
    );
  }
}

class _DetailsView extends ConsumerWidget {
  const _DetailsView({required this.suggestion});

  final Suggestion suggestion;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final name = suggestion.placeName;

    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this suggestion?'),
        content: Text(suggestion.canEdit
            ? '"$name" will be withdrawn and won\'t be reviewed.'
            : '"$name" will be removed from My suggestions.'),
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
    // Leave the screen first, so it never shows "not found" for a moment.
    router.pop();
    ref.read(suggestionRepositoryProvider).deleteSuggestion(uid, suggestion.id);
    messenger.showSnackBar(SnackBar(content: Text('"$name" deleted')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sent = suggestion.sentAt;
    final meta = [
      suggestion.country,
      suggestion.categoryLabel,
      if (sent != null) 'Sent ${DateFormat('d MMM y').format(sent)}',
    ].join(' · ');

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(
            suggestion: suggestion,
            onEdit: suggestion.canEdit
                ? () => context.push('/suggestions/${suggestion.id}/edit')
                : null,
            onDelete: () => _confirmDelete(context, ref),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SuggestionStatusChip(status: suggestion.status),
                const SizedBox(height: 12),
                Text(suggestion.placeName, style: text.headlineMedium),
                const SizedBox(height: 4),
                Text(meta,
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 20),
                _TextCard(label: "What's there", body: suggestion.description),
                const SizedBox(height: 12),
                _TextCard(
                    label: "Why it's a hidden gem",
                    body: suggestion.whySpecial),
                const SizedBox(height: 12),
                _TeamNote(suggestion: suggestion),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Photo (or category colour and icon) with back, edit and ⋮ buttons.
class _Header extends StatelessWidget {
  const _Header({
    required this.suggestion,
    required this.onEdit,
    required this.onDelete,
  });

  final Suggestion suggestion;
  final VoidCallback? onEdit; // null once reviewed: no edit button
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top; // status bar
    final onAccent = context.offPath.onAccent;

    return SizedBox(
      height: 200 + topInset,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (suggestion.hasPhoto)
            NetworkPhoto(url: suggestion.photoLink)
          else
            CategoryTile(category: suggestion.category, iconSize: 72),
          if (!suggestion.hasPhoto)
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Text(
                'No photo link added',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: onAccent),
              ),
            ),
          Positioned(
            top: topInset + 4,
            left: 8,
            right: 8,
            child: Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Back',
                  onPressed: () => context.pop(),
                ),
                const Spacer(),
                if (onEdit != null)
                  CircleIconButton(
                    icon: Icons.edit_outlined,
                    tooltip: 'Edit',
                    onPressed: onEdit!,
                  ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Material(
                    color: Theme.of(context).colorScheme.surface,
                    shape: const CircleBorder(),
                    child: PopupMenuButton<String>(
                      tooltip: 'More options',
                      icon: const Icon(Icons.more_vert),
                      onSelected: (_) => onDelete(),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'delete',
                          child: ListTile(
                            leading: Icon(Icons.delete_outline,
                                color: Theme.of(context).colorScheme.error),
                            title: Text(
                              'Delete',
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error),
                            ),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White card with a grey label and the user's text.
class _TextCard extends StatelessWidget {
  const _TextCard({required this.label, required this.body});

  final String label;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
              text.titleSmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          Text(body, style: text.bodyLarge),
        ],
      ),
    );
  }
}

/// Pale purple card for the OffPath team's note (the brand colour, so it
/// reads as "from the team").
class _TeamNote extends StatelessWidget {
  const _TeamNote({required this.suggestion});

  final Suggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final note = suggestion.reviewNote?.trim() ?? '';

    final (words, italic) = note.isNotEmpty
        ? (note, false)
        : suggestion.canEdit
        ? ('Shown here once your suggestion has been reviewed.', true)
        : ("The OffPath team didn't add a note.", true);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: scheme.primary,
            child: Icon(Icons.forum_outlined, color: scheme.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Note from OffPath',
                    style: text.titleMedium?.copyWith(color: scheme.primary)),
                const SizedBox(height: 4),
                Text(
                  words,
                  style: text.bodyMedium?.copyWith(
                    fontStyle: italic ? FontStyle.italic : null,
                    color: italic ? scheme.onSurfaceVariant : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}