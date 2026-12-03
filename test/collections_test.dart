import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/core/data/collections.dart';

void main() {
  test('finds a collection by its id', () {
    expect(collectionById('remote-escapes')?.label, 'Remote escapes');
  });

  test('an unknown id gives null', () {
    expect(collectionById('no-such-collection'), isNull);
  });
}