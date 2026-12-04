import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/data/models/destination.dart';
import 'package:offpath/data/models/photo.dart';
import 'package:offpath/data/models/trip.dart';

void main() {
  group('Destination.fromMap', () {
    test('reads a full Firestore document', () {
      final d = Destination.fromMap('fogo', {
        'name': 'Fogo',
        'country': 'Cape Verde',
        'location': {'lat': 14.95, 'lng': -24}, // an int still becomes a double
        'categories': ['nature', 'adventure'],
        'collections': ['remote-escapes'],
        'featured': true,
        'travelInfo': {'bestTime': 'November–June'},
        'photo': {'url': 'https://example.com/fogo.jpg', 'author': 'A. Photographer'},
      });

      expect(d.id, 'fogo');
      expect(d.name, 'Fogo');
      expect(d.lat, 14.95);
      expect(d.lng, -24.0);
      expect(d.categories, ['nature', 'adventure']);
      expect(d.featured, isTrue);
      expect(d.travelInfo.bestTime, 'November–June');
      expect(d.travelInfo.currency, ''); // missing inner field
    });

    test('a nearly empty document falls back to safe defaults', () {
      final d = Destination.fromMap('x', {});

      expect(d.name, 'Unnamed destination');
      expect(d.lat, 0); // so the Maps button is hidden
      expect(d.categories, isEmpty);
      expect(d.featured, isFalse);
      expect(d.photo.author, 'Unknown');
    });

    test('non-text entries in lists are skipped, not crashed on', () {
      final d = Destination.fromMap('x', {
        'categories': ['culture', 3, null, 'food'],
      });
      expect(d.categories, ['culture', 'food']);
    });
  });

  test('photo credit follows the licence format', () {
    const photo = Photo(url: '', author: 'Jane Doe', licence: 'CC BY-SA 4.0');
    expect(photo.credit, 'Photo: Jane Doe · CC BY-SA 4.0');
  });

  group('Trip toMap / fromMap', () {
    test('a trip survives the round trip to Firestore and back', () {
      final trip = Trip(
        id: 'euro',
        title: 'Euro trip',
        destinationId: 'gjirokaster',
        destinationName: 'Gjirokastër',
        country: 'Albania',
        photoUrl: 'https://example.com/g.jpg',
        startDate: DateTime(2027, 6, 14),
        endDate: DateTime(2027, 6, 18),
        notes: 'Castle at sunset',
        visited: true,
      );

      final copy = Trip.fromMap(trip.id, trip.toMap());

      expect(copy.title, 'Euro trip');
      expect(copy.place, 'Gjirokastër, Albania');
      expect(copy.startDate, DateTime(2027, 6, 14));
      expect(copy.endDate, DateTime(2027, 6, 18));
      expect(copy.dayCount, 5);
      expect(copy.notes, 'Castle at sunset');
      expect(copy.visited, isTrue);
    });

    test('dates are stored as Firestore Timestamps', () {
      final map = Trip(
        id: 't',
        title: 'T',
        destinationId: 'd',
        destinationName: 'D',
        country: '',
        photoUrl: '',
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 1, 2),
      ).toMap();

      expect(map['startDate'], isA<Timestamp>());
      expect(map['visited'], isNull); // "Did you go?" not answered yet
    });

    test('missing fields get safe defaults', () {
      final trip = Trip.fromMap('t', {});
      expect(trip.title, 'Untitled trip');
      expect(trip.notes, '');
      expect(trip.visited, isNull);
    });
  });
}