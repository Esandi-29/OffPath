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
    description: '[Your line for Underrated nature]',
  ),
  CollectionInfo(
    id: 'remote-escapes',
    label: 'Remote escapes',
    icon: Icons.terrain_outlined,
    description: '[Your line for Remote escapes]',
  ),
  CollectionInfo(
    id: 'cultural-heritage',
    label: 'Cultural heritage',
    icon: Icons.account_balance_outlined,
    description: '[Your line for Cultural heritage]',
  ),
  CollectionInfo(
    id: 'hidden-villages',
    label: 'Hidden villages',
    icon: Icons.holiday_village_outlined,
    description: '[Your line for Hidden villages]',
  ),
  CollectionInfo(
    id: 'local-food',
    label: 'Local food',
    icon: Icons.restaurant_outlined,
    description: '[Your line for Local food]',
  ),
];

/// The collection with this id, or null if there isn't one.
CollectionInfo? collectionById(String id) {
  for (final collection in collections) {
    if (collection.id == id) return collection;
  }
  return null;
}