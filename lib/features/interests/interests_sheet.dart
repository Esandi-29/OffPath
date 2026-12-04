import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'interest_chip.dart';
import 'interests_providers.dart';

/// Opens the "Travel interests" bottom sheet (mockup 24a).
Future<void> showInterestsSheet(BuildContext context, List<String> current) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _InterestsSheet(initial: current),
  );
}

/// The chips ticked in the open sheet. null = not changed yet, so the
/// sheet shows the saved interests. Reset each time the sheet closes.
class _ChosenInterests extends Notifier<List<String>?> {
  @override
  List<String>? build() => null;

  void set(List<String> chosen) => state = chosen;
}

final _chosenInterestsProvider =
NotifierProvider.autoDispose<_ChosenInterests, List<String>?>(
  _ChosenInterests.new,
);

class _InterestsSheet extends ConsumerWidget {
  const _InterestsSheet({required this.initial});

  final List<String> initial; // the saved interests

  void _save(BuildContext context, WidgetRef ref, List<String> chosen) {
    final messenger = ScaffoldMessenger.of(context);
    saveInterests(ref, chosen); // not awaited: works offline
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Travel interests saved')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(_chosenInterestsProvider) ?? initial;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Travel interests', style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Choose what you enjoy. Picked for you on Discover uses these.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            InterestPicker(
              selected: chosen.toSet(),
              onChanged: (list) =>
                  ref.read(_chosenInterestsProvider.notifier).set(list),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _save(context, ref, chosen),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}