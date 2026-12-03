import 'package:material_ui/material_ui.dart';

/// A curated collection shown on Discover. The id matches the
/// `collections` list on each destination in Firestore.
class CollectionInfo {
  const CollectionInfo({
    required this.id,
    required this.label,
    required this.icon,
    required this.description,
  });

  final String id;
  final String label;
  final IconData icon;
  final String description;
}

/// The five collections, in the order Discover shows them.
const collections = [
  CollectionInfo(
    id: 'underrated-nature',
    label: 'Underrated nature',
    icon: Icons.forest_outlined,
    description: 'Discover breathtaking natural landscapes and quiet outdoor escapes beyond the usual tourist trails.',
  ),
  CollectionInfo(
    id: 'remote-escapes',
    label: 'Remote escapes',
    icon: Icons.terrain_outlined,
    description: 'Venture off the beaten path to remote destinations where adventure, tranquillity and nature come together.',
  ),
  CollectionInfo(
    id: 'cultural-heritage',
    label: 'Cultural heritage',
    icon: Icons.account_balance_outlined,
    description: 'Explore historic places, timeless architecture and local traditions shaped by generations of culture.',
  ),
  CollectionInfo(
    id: 'hidden-villages',
    label: 'Hidden villages',
    icon: Icons.holiday_village_outlined,
    description: 'Wander through charming lesser-known villages and experience the authentic rhythm of local life.',
  ),
  CollectionInfo(
    id: 'local-food',
    label: 'Local food',
    icon: Icons.restaurant_outlined,
    description: 'Taste your way through regional specialities, traditional recipes and food cultures worth travelling for.',
  ),
];

/// The collection with this id, or null if there isn't one.
CollectionInfo? collectionById(String id) {
  for (final collection in collections) {
    if (collection.id == id) return collection;
  }
  return null;
}