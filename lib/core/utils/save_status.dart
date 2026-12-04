import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether a form is waiting for the server, and the error to show.
/// Replaces the `_saving` / `_error` fields that used setState.
class SaveStatus {
  const SaveStatus({this.saving = false, this.error});

  final bool saving;
  final String? error; // e.g. "No internet connection…"
}

/// One status per form, keyed by a name such as 'edit-name'.
class SaveStatusNotifier extends Notifier<SaveStatus> {
  SaveStatusNotifier(this.form);

  final String form;

  @override
  SaveStatus build() => const SaveStatus();

  /// Spinner on, any old error cleared.
  void start() => state = const SaveStatus(saving: true);

  /// Spinner off, message shown.
  void fail(String message) => state = SaveStatus(error: message);
}

final saveStatusProvider =
NotifierProvider.autoDispose.family<SaveStatusNotifier, SaveStatus, String>(
  SaveStatusNotifier.new,
);