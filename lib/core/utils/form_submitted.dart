import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Has this form's Save been pressed yet? Before that, errors stay hidden;
/// after it, fields re-check as the user types. Replaces a setState flag.
class FormSubmitted extends Notifier<bool> {
  FormSubmitted(this.form);

  final String form; // 'trip', 'activity' or 'suggestion'

  @override
  bool build() => false;

  void mark() => state = true;
}

final formSubmittedProvider =
NotifierProvider.autoDispose.family<FormSubmitted, bool, String>(
  FormSubmitted.new,
);