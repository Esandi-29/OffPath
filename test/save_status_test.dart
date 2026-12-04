import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
}