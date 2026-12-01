/// Form validators. Each returns an error message, or null when valid.
/// Kept separate from the screens so they can be unit tested (task 5.1).
abstract final class Validators {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your name.';
    if (v.length > 40) return 'Name must be 40 characters or fewer.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email.';
    if (!_emailPattern.hasMatch(v)) return 'Please enter a valid email address.';
    return null;
  }

  /// Login only checks a password was entered.
  static String? loginPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Please enter your password.' : null;

  /// Registration: Firebase requires at least 6 characters.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter a password.';
    if (v.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }

  // ---- Trip form ----

  static String? tripName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter a trip name.';
    if (v.length > 40) return 'Trip name must be 40 characters or fewer.';
    return null;
  }

  static String? tripDestination(String? destinationId) =>
      (destinationId == null || destinationId.isEmpty)
          ? 'Please choose a destination.'
          : null;

  /// The date picker can't return an end before the start, so the second
  /// check is a safety net (e.g. for bad data loaded from Firestore).
  static String? tripDates(DateTime? start, DateTime? end) {
    if (start == null || end == null) return 'Choose your trip dates.';
    if (end.isBefore(start)) return "End date can't be before start date.";
    return null;
  }

  static String? tripNotes(String? value) =>
      (value ?? '').length > 500 ? 'Notes must be 500 characters or fewer.' : null;

  // ---- Activity form ----

  static String? activityTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter an activity title.';
    if (v.length > 60) return 'Title must be 60 characters or fewer.';
    return null;
  }

  static String? activityNote(String? value) =>
      (value ?? '').length > 200 ? 'Note must be 200 characters or fewer.' : null;

  // ---- Suggest a Gem form ----

  static String? suggestionPlace(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter the place name.';
    if (v.length > 60) return 'Place name must be 60 characters or fewer.';
    return null;
  }

  static String? suggestionCountry(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter the country.';
    if (v.length > 40) return 'Country must be 40 characters or fewer.';
    return null;
  }

  static String? suggestionCategory(String? category) =>
      category == null ? 'Choose a category.' : null;

  static String? suggestionDescription(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "Please describe what's there.";
    if (v.length > 500) return 'Keep this to 500 characters or fewer.';
    return null;
  }

  static String? suggestionWhy(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return "Please say why it's a hidden gem.";
    if (v.length > 500) return 'Keep this to 500 characters or fewer.';
    return null;
  }

  /// Optional, but if it's there it must be a full web link.
  static String? suggestionPhotoLink(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    final isWebLink = uri != null &&
        uri.isAbsolute &&
        (uri.scheme == 'https' || uri.scheme == 'http');
    if (!isWebLink) return 'Enter a full link starting with https://';
    if (v.length > 300) return 'Link must be 300 characters or fewer.';
    return null;
  }
}