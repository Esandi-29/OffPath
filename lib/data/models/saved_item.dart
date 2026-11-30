import 'package:cloud_firestore/cloud_firestore.dart';

import 'destination.dart';
import 'experience.dart';

enum SavedType { destination, experience }

/// Something the user has hearted (users/{uid}/saved/{id}).
/// The id is built from what was saved, e.g. "destination_narangala", so the
/// same thing can't be saved twice and unsaving is a direct delete.
class SavedItem {
  const SavedItem({
    required this.id,
    required this.type,
    required this.destinationId,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.savedAt,
    this.experienceId,
  });

  final String id;
  final SavedType type;
  final String destinationId; // for experiences: the destination they belong to
  final String? experienceId; // only for experiences
  final String title; // "Narangala" or "Summit sunrise hike"
  final String subtitle; // country, or the experience's destination name
  final String imageUrl;
  final DateTime savedAt; // newest first in the Saved tab

  bool get isDestination => type == SavedType.destination;

  /// A copy with a new save time (stamped at the moment the heart is tapped).
  SavedItem withSavedAt(DateTime time) => SavedItem(
    id: id,
    type: type,
    destinationId: destinationId,
    experienceId: experienceId,
    title: title,
    subtitle: subtitle,
    imageUrl: imageUrl,
    savedAt: time,
  );

  /// The fixed document id for a destination or an experience.
  static String idFor(String destinationId, [String? experienceId]) =>
      experienceId == null
          ? 'destination_$destinationId'
          : 'experience_${destinationId}_$experienceId';

  factory SavedItem.fromDestination(Destination destination) => SavedItem(
    id: idFor(destination.id),
    type: SavedType.destination,
    destinationId: destination.id,
    title: destination.name,
    subtitle: destination.country,
    imageUrl: destination.photo.url,
    savedAt: DateTime.now(),
  );

  factory SavedItem.fromExperience(
      Destination destination,
      Experience experience,
      ) =>
      SavedItem(
        id: idFor(destination.id, experience.id),
        type: SavedType.experience,
        destinationId: destination.id,
        experienceId: experience.id,
        title: experience.title,
        subtitle: destination.name,
        imageUrl: experience.photo.url,
        savedAt: DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'destinationId': destinationId,
    'experienceId': experienceId,
    'title': title,
    'subtitle': subtitle,
    'imageUrl': imageUrl,
    'savedAt': Timestamp.fromDate(savedAt),
  };

  factory SavedItem.fromMap(String id, Map<String, dynamic> map) => SavedItem(
    id: id,
    type: map['type'] == 'experience'
        ? SavedType.experience
        : SavedType.destination,
    destinationId: map['destinationId'] as String? ?? '',
    experienceId: map['experienceId'] as String?,
    title: map['title'] as String? ?? '',
    subtitle: map['subtitle'] as String? ?? '',
    imageUrl: map['imageUrl'] as String? ?? '',
    savedAt: (map['savedAt'] as Timestamp?)?.toDate() ?? DateTime(2000),
  );
}