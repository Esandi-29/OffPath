import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../errors/write_errors.dart';

/// Sits around the whole app and shows a snackbar whenever a Firestore
/// write is rejected (see WriteErrors).
class WriteErrorListener extends StatefulWidget {
  const WriteErrorListener({super.key, required this.child});

  final Widget child;

  @override
  State<WriteErrorListener> createState() => _WriteErrorListenerState();
}

class _WriteErrorListenerState extends State<WriteErrorListener> {
  late final StreamSubscription<String> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = WriteErrors.messages.listen(_show);
  }

  void _show(String message) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: scheme.error,
          content: Row(
            children: [
              Icon(Icons.error_outline, color: scheme.onError),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: scheme.onError)),
              ),
            ],
          ),
        ),
      );
  }

  @override
  void dispose() {
    _subscription.cancel(); // stop listening when the app closes
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
