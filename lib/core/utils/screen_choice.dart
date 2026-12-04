import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something the user picks on a screen: a filter chip, a category, a day,
/// search text. One reusable notifier instead of setState in each screen.
/// Each screen makes its own provider with its own starting value.
class ScreenChoice<T> extends Notifier<T> {
  ScreenChoice(this.initial);

  final T initial;

  @override
  T build() => initial;

  void select(T value) => state = value;
}