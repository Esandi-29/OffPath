import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/save_status.dart';
import '../../core/utils/validators.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_providers.dart';

/// Opens the "Reset your password" sheet with the email from the Login
/// form already filled in, so the user doesn't have to type it twice.
Future<void> showForgotPasswordSheet(BuildContext context, String email) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // moves up above the keyboard
    showDragHandle: true,
    builder: (context) => _ForgotPasswordSheet(initialEmail: email.trim()),
  );
}

class _ForgotPasswordSheet extends ConsumerStatefulWidget {
  const _ForgotPasswordSheet({required this.initialEmail});

  final String initialEmail;

  @override
  ConsumerState<_ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

// Stateful only for the text controller and form key; sending/error
// state lives in saveStatusProvider.
class _ForgotPasswordSheetState extends ConsumerState<_ForgotPasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    // Read these before the await: the sheet may be gone afterwards.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final status = ref.read(saveStatusProvider('reset-password').notifier);
    final email = _email.text.trim();

    status.start();
    try {
      // Awaited: only the server can send the email.
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'If an account exists for $email, a reset link is on its way. '
                'Check your inbox.',
          ),
        ),
      );
    } on AuthFailure catch (e) {
      if (!mounted) return; // sheet closed while waiting
      status.fail(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(saveStatusProvider('reset-password'));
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
            Text('Reset your password', style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              "Enter your account email and we'll send you a link to "
                  'choose a new password.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              autofocus: widget.initialEmail.isEmpty,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: Validators.email,
              onFieldSubmitted: (_) => _send(),
            ),
            if (status.error != null) ...[
              const SizedBox(height: 4),
              Text(status.error!,
                  style: text.bodyMedium?.copyWith(color: scheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: status.saving ? null : _send,
              child: status.saving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Send reset link'),
            ),
          ],
        ),
      ),
    );
  }
}