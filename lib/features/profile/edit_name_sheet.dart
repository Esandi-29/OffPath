import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/save_status.dart';
import '../../core/utils/validators.dart';
import '../../data/repositories/auth_repository.dart';
import '../auth/auth_providers.dart';

/// Opens the "Edit name" bottom sheet with [currentName] filled in.
Future<void> showEditNameSheet(BuildContext context, String currentName) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet move up above the keyboard
    showDragHandle: true,
    builder: (context) => _EditNameSheet(currentName: currentName),
  );
}

class _EditNameSheet extends ConsumerStatefulWidget {
  const _EditNameSheet({required this.currentName});

  final String currentName;

  @override
  ConsumerState<_EditNameSheet> createState() => _EditNameSheetState();
}

// Still stateful only for the text controller and form key (they need
// dispose). The saving/error state lives in saveStatusProvider.
class _EditNameSheetState extends ConsumerState<_EditNameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.currentName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    // Read these before the await: the sheet may be gone afterwards.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final status = ref.read(saveStatusProvider('edit-name').notifier);

    status.start();
    try {
      // Awaited (unlike Firestore writes): Auth needs the server to agree.
      await ref.read(authRepositoryProvider).updateDisplayName(_name.text);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Name updated')));
    } on AuthFailure catch (e) {
      if (!mounted) return; // sheet closed while waiting
      status.fail(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(saveStatusProvider('edit-name'));
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + keyboard),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Edit name', style: text.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Display name'),
              validator: Validators.name,
              onFieldSubmitted: (_) => _save(),
            ),
            if (status.error != null) ...[
              const SizedBox(height: 4),
              Text(status.error!,
                  style: text.bodyMedium?.copyWith(color: scheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: status.saving ? null : _save,
              child: status.saving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}