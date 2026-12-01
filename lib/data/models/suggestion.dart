import 'package:cloud_firestore/cloud_firestore.dart';

/// Pending until the OffPath team reviews it in the Firebase console.
enum SuggestionStatus { pending, added, notAdded }

/// A hidden gem the user suggested (users/{uid}/suggestions/{id}).
class Suggestion {
  const Suggestion({
    required this.id,
    required this.placeName,
    required this.country,
    required this.category,
    required this.description,
    required this.whySpecial,
    this.photoLink = '',
    this.status = SuggestionStatus.pending,
    this.reviewNote,
    this.sentAt,
  });

  final String id;
  final String placeName;
  final String country;
  final String category; // nature, culture, food or adventure
  final String description; // what's there
  final String whySpecial; // why it's a hidden gem
  final String photoLink; // optional, '' if none
  final SuggestionStatus status; // set in the console, never by the app
  final String? reviewNote; // note from the OffPath team, after review
  final DateTime? sentAt;

  /// The four categories, in the order the form shows them.
  static const categories = {
    'nature': 'Nature',
    'culture': 'Culture',
    'food': 'Food',
    'adventure': 'Adventure',
  };

  String get categoryLabel => categories[category] ?? category;

  /// Only suggestions that haven't been reviewed yet can be edited.
  bool get canEdit => status == SuggestionStatus.pending;

  bool get hasPhoto => photoLink.isNotEmpty;

  /// The fields the user writes. Status, review note and sent time are
  /// left out on purpose: the repository and the console manage those.
  Map<String, dynamic> toMap() => {
    'placeName': placeName.trim(),
    'country': country.trim(),
    'category': category,
    'description': description.trim(),
    'whySpecial': whySpecial.trim(),
    'photoLink': photoLink.trim(),
  };

  /// Builds a Suggestion from a Firestore document, with safe defaults.
  factory Suggestion.fromMap(String id, Map<String, dynamic> map) => Suggestion(
    id: id,
    placeName: map['placeName'] as String? ?? '',
    country: map['country'] as String? ?? '',
    category: map['category'] as String? ?? 'nature',
    description: map['description'] as String? ?? '',
    whySpecial: map['whySpecial'] as String? ?? '',
    photoLink: map['photoLink'] as String? ?? '',
    status: statusFrom(map['status']),
    reviewNote: map['reviewNote'] as String?,
    sentAt: (map['sentAt'] as Timestamp?)?.toDate(),
  );

  /// 'added' and 'not_added' are typed in the console; anything else,
  /// including a missing value, counts as pending.
  static SuggestionStatus statusFrom(Object? value) => switch (value) {
    'added' => SuggestionStatus.added,
    'not_added' => SuggestionStatus.notAdded,
    _ => SuggestionStatus.pending,
  };
}