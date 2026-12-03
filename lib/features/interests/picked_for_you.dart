import '../../data/models/destination.dart';

/// Destinations to recommend for the user's [interests]:
/// - only places with at least one matching category,
/// - leaving out places the user has already visited ([visitedIds]),
/// - most matching categories first, then featured, then the usual order,
/// - at most [limit] of them.
List<Destination> pickedForYou(
    List<Destination> destinations, {
      required List<String> interests,
      Set<String> visitedIds = const {},
      int limit = 6,
    }) {
  if (interests.isEmpty) return const [];

  int matches(Destination d) => d.categories.where(interests.contains).length;

  final candidates = destinations
      .where((d) => matches(d) > 0 && !visitedIds.contains(d.id))
      .toList()
    ..sort((a, b) {
      final byMatches = matches(b).compareTo(matches(a)); // more first
      if (byMatches != 0) return byMatches;
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return a.sortOrder.compareTo(b.sortOrder);
    });

  return candidates.take(limit).toList();
}

/// The destination's categories the user likes, for the tags on its card.
List<String> matchingCategories(Destination destination, List<String> interests) =>
    destination.categories.where(interests.contains).toList();