import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/data/models/saved_item.dart';

void main() {
  group('Saved item ids', () {
    test('a destination always gets the same id', () {
      expect(SavedItem.idFor('narangala'), 'destination_narangala');
      expect(SavedItem.idFor('narangala'), SavedItem.idFor('narangala'));
    });

    test('an experience id includes its destination', () {
      expect(SavedItem.idFor('narangala', 'summit-sunrise'),
          'experience_narangala_summit-sunrise');
      // Different from the destination's own id, so both can be saved.
      expect(SavedItem.idFor('narangala', 'summit-sunrise'),
          isNot(SavedItem.idFor('narangala')));
    });
  });

  test('a saved experience survives toMap and fromMap', () {
    final item = SavedItem(
      id: SavedItem.idFor('narangala', 'summit-sunrise'),
      type: SavedType.experience,
      destinationId: 'narangala',
      experienceId: 'summit-sunrise',
      title: 'Summit sunrise hike',
      subtitle: 'Narangala',
      imageUrl: 'https://example.com/hike.jpg',
      savedAt: DateTime(2026, 12, 1, 9, 30),
    );

    final copy = SavedItem.fromMap(item.id, item.toMap());

    expect(copy.type, SavedType.experience);
    expect(copy.isDestination, isFalse);
    expect(copy.experienceId, 'summit-sunrise');
    expect(copy.subtitle, 'Narangala');
    expect(copy.savedAt, DateTime(2026, 12, 1, 9, 30));
  });
}