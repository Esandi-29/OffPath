import '../../data/models/trip.dart';

/// Up to two capital letters for the avatar: first and last name
/// ("Esandi Earambepola" → "EE"), or the email's first letter if there's no name.
String initialsOf(String? name, String email) {
  final words = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) {
    return email.isEmpty ? '?' : email[0].toUpperCase();
  }
  final first = words.first[0];
  final last = words.length > 1 ? words.last[0] : '';
  return (first + last).toUpperCase();
}

/// How many different destinations the user has marked as visited.
/// Two visited trips to Narangala still count as one place.
int visitedPlaceCount(List<Trip> trips) => trips
    .where((trip) => trip.visited == true)
    .map((trip) => trip.destinationId)
    .toSet()
    .length;
