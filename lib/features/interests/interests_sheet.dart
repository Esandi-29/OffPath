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

class _InterestsSheet extends ConsumerStatefulWidget {
  const _InterestsSheet({required this.initial});

  final List<String> initial;

  @override
  ConsumerState<_InterestsSheet> createState() => _InterestsSheetState();
}

class _InterestsSheetState extends ConsumerState<_InterestsSheet> {
  late List<String> _chosen = widget.initial;

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    saveInterests(ref, _chosen); // not awaited: works offline
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Travel interests saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              selected: _chosen.toSet(),
              onChanged: (chosen) => setState(() => _chosen = chosen),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}