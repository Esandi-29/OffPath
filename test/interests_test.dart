import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/core/data/categories.dart';
import 'package:offpath/data/models/destination.dart';
import 'package:offpath/data/models/photo.dart';
import 'package:offpath/features/interests/picked_for_you.dart';

/// A destination with only the fields the picker looks at.
Destination place(String id, List<String> categories,
    {bool featured = false, int order = 0}) =>
    Destination(
      id: id,
      name: id,
      country: '',
      region: '',
      continent: '',
      lat: 0,
      lng: 0,
      categories: categories,
      collections: const [],
      featured: featured,
      shortDescription: '',
      overview: '',
      whyHiddenGem: '',
      travelInfo: const TravelInfo(
          bestTime: '', gettingThere: '', language: '', currency: ''),
      photo: const Photo(url: '', author: '', licence: ''),
      sortOrder: order,
    );

void main() {
  final all = [
    place('chitkul', ['nature'], order: 1),
    place('shaxi', ['nature', 'food'], order: 2),
    place('mardin', ['culture'], order: 3),
    place('jinan', ['food'], featured: true, order: 4),
  ];

  group('pickedForYou', () {
    test('no interests means no picks', () {
      expect(pickedForYou(all, interests: const []), isEmpty);
    });

    test('most matches first, then featured, and no non-matches', () {
      final picks = pickedForYou(all, interests: ['nature', 'food']);
      // shaxi matches 2; jinan (featured) and chitkul match 1; mardin 0.
      expect(picks.map((d) => d.id), ['shaxi', 'jinan', 'chitkul']);
    });

    test('leaves out places already visited', () {
      final picks = pickedForYou(all,
          interests: ['nature', 'food'], visitedIds: {'shaxi'});
      expect(picks.map((d) => d.id), ['jinan', 'chitkul']);
    });

    test('shows at most six', () {
      final many = [for (var i = 0; i < 8; i++) place('p$i', ['nature'])];
      expect(pickedForYou(many, interests: ['nature']), hasLength(6));
    });

    test('tags show only the matching categories', () {
      final narangala = place('narangala', ['nature', 'adventure']);
      expect(matchingCategories(narangala, ['adventure']), ['adventure']);
    });
  });

  group('category labels', () {
    test('labels come back in display order', () {
      expect(categoryLabelsFor(['food', 'nature']), ['Nature', 'Food']);
    });

    test('joinWithAnd reads naturally', () {
      expect(joinWithAnd(['Nature']), 'Nature');
      expect(joinWithAnd(['Nature', 'Food']), 'Nature and Food');
      expect(joinWithAnd(['Nature', 'Culture', 'Food']),
          'Nature, Culture and Food');
    });
  });
}