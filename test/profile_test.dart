import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/data/models/trip.dart';
import 'package:offpath/features/profile/profile_format.dart';

Trip trip(String id, String destinationId, {bool? visited}) => Trip(
      id: id,
      title: 'Trip $id',
      destinationId: destinationId,
      destinationName: destinationId,
      country: '',
      photoUrl: '',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 3),
      visited: visited,
    );

void main() {
  group('initialsOf', () {
    test('uses the first and last name', () {
      expect(initialsOf('Esandi Earambepola', 'e@x.com'), 'EE');
      expect(initialsOf('mary ann lee', 'm@x.com'), 'ML');
    });

    test('one name gives one letter', () {
      expect(initialsOf('Esandi', 'e@x.com'), 'E');
    });

    test('no name falls back to the email', () {
      expect(initialsOf(null, 'js1980@gmail.com'), 'J');
      expect(initialsOf('   ', 'js1980@gmail.com'), 'J');
    });
  });

  test('visitedPlaceCount counts each visited destination once', () {
    final trips = [
      trip('1', 'mardin', visited: true),
      trip('2', 'mardin', visited: true), // same place again
      trip('3', 'chitkul', visited: true),
      trip('4', 'monsaraz', visited: false), // said "No"
      trip('5', 'fogo'), // not answered
    ];
    expect(visitedPlaceCount(trips), 2);
  });
}
