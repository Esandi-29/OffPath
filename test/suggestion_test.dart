import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/core/utils/validators.dart';
import 'package:offpath/data/models/suggestion.dart';

void main() {
  group('Suggestion', () {
    test('reads a reviewed suggestion from Firestore', () {
      final suggestion = Suggestion.fromMap('ella', {
        'placeName': 'Ella Rock trail',
        'country': 'Sri Lanka',
        'category': 'nature',
        'description': 'A quiet trail above the tea fields.',
        'whySpecial': 'Most visitors stop at the viewpoint below.',
        'photoLink': '',
        'status': 'not_added',
        'reviewNote': 'Already well known.',
        'sentAt': Timestamp.fromDate(DateTime(2026, 12, 1, 20, 15)),
      });

      expect(suggestion.status, SuggestionStatus.notAdded);
      expect(suggestion.reviewNote, 'Already well known.');
      expect(suggestion.categoryLabel, 'Nature');
      expect(suggestion.canEdit, isFalse); // reviewed: read-only
      expect(suggestion.hasPhoto, isFalse);
    });

    test('an unknown or missing status counts as pending', () {
      expect(Suggestion.statusFrom(null), SuggestionStatus.pending);
      expect(Suggestion.statusFrom('something'), SuggestionStatus.pending);
      expect(Suggestion.statusFrom('added'), SuggestionStatus.added);
    });

    test('toMap never sends the status or the review note', () {
      const suggestion = Suggestion(
        id: 'x',
        placeName: '  Berat old town ',
        country: 'Albania',
        category: 'culture',
        description: 'Ottoman houses on a hillside.',
        whySpecial: 'Quieter than Gjirokastër.',
        status: SuggestionStatus.added,
        reviewNote: 'Thanks!',
      );
      final map = suggestion.toMap();

      expect(map.containsKey('status'), isFalse);
      expect(map.containsKey('reviewNote'), isFalse);
      expect(map['placeName'], 'Berat old town'); // trimmed
    });
  });

  group('Suggestion validators', () {
    test('place name is required and at most 60 characters', () {
      expect(Validators.suggestionPlace(''), 'Please enter the place name.');
      expect(Validators.suggestionPlace('a' * 61),
          'Place name must be 60 characters or fewer.');
      expect(Validators.suggestionPlace('Ella Rock trail'), isNull);
    });

    test('photo link is optional but must be a web link', () {
      expect(Validators.suggestionPhotoLink(''), isNull);
      expect(Validators.suggestionPhotoLink('ella-rock.jpg'),
          'Enter a full link starting with https://');
      expect(Validators.suggestionPhotoLink('https://example.com/ella.jpg'),
          isNull);
    });
  });
}