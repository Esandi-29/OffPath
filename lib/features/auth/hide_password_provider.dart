import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Is the password hidden?" for one screen, replacing setState.
/// The screen name is the key, so Login and Register each get their own
/// value. autoDispose resets it to hidden whenever the screen closes.
class HidePassword extends Notifier<bool> {
  HidePassword(this.screen);

  final String screen; // 'login' or 'register'

  @override
  bool build() => true; // passwords start hidden

  void flip() => state = !state;
}

final hidePasswordProvider =
NotifierProvider.autoDispose.family<HidePassword, bool, String>(
  HidePassword.new,
);