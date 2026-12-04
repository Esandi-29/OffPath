import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/core/utils/form_submitted.dart';
import 'package:offpath/core/utils/screen_choice.dart';
import 'package:offpath/core/utils/save_status.dart';

void main() {
  test('start shows the spinner, fail shows the message', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Listening keeps the autoDispose provider alive during the test.
    container.listen(saveStatusProvider('test'), (_, _) {});
    final status = container.read(saveStatusProvider('test').notifier);

    expect(container.read(saveStatusProvider('test')).saving, isFalse);

    status.start();
    expect(container.read(saveStatusProvider('test')).saving, isTrue);

    status.fail('No internet connection.');
    final now = container.read(saveStatusProvider('test'));
    expect(now.saving, isFalse);
    expect(now.error, 'No internet connection.');
  });

  test('a form counts as submitted only after mark()', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(formSubmittedProvider('trip'), (_, _) {});

    expect(container.read(formSubmittedProvider('trip')), isFalse);
    container.read(formSubmittedProvider('trip').notifier).mark();
    expect(container.read(formSubmittedProvider('trip')), isTrue);
    // Another form keeps its own flag.
    expect(container.read(formSubmittedProvider('activity')), isFalse);
  });

  test('ScreenChoice starts at its first value and changes on select', () {
    final choice = NotifierProvider.autoDispose<ScreenChoice<String>, String>(
      () => ScreenChoice('all'),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(choice, (_, _) {});

    expect(container.read(choice), 'all');
    container.read(choice.notifier).select('food');
    expect(container.read(choice), 'food');
  });
}
