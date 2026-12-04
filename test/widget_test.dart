import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/app.dart';
import 'package:offpath/core/network/connectivity_providers.dart';
import 'package:offpath/core/widgets/destination_card.dart';
import 'package:offpath/data/models/activity.dart';
import 'package:offpath/data/models/app_user.dart';
import 'package:offpath/data/models/destination.dart';
import 'package:offpath/data/models/experience.dart';
import 'package:offpath/data/models/photo.dart';
import 'package:offpath/data/models/saved_item.dart';
import 'package:offpath/data/models/trip.dart';
import 'package:offpath/data/repositories/activity_repository.dart';
import 'package:offpath/data/repositories/auth_repository.dart';
import 'package:offpath/data/repositories/destination_repository.dart';
import 'package:offpath/data/repositories/saved_repository.dart';
import 'package:offpath/data/repositories/trip_repository.dart';
import 'package:offpath/features/auth/auth_providers.dart';
import 'package:offpath/features/destination/destination_providers.dart';
import 'package:offpath/features/itinerary/activity_providers.dart';
import 'package:offpath/features/saved/saved_providers.dart';
import 'package:offpath/features/trips/trip_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offpath/data/models/suggestion.dart';
import 'package:offpath/data/repositories/suggestion_repository.dart';
import 'package:offpath/features/suggestions/suggestion_providers.dart';
import 'package:offpath/data/repositories/interests_repository.dart';
import 'package:offpath/features/interests/interest_chip.dart';
import 'package:offpath/features/interests/interests_providers.dart';

/// Stands in for Firebase Auth in tests: always signed in as [user] (or signed out).
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.user);

  final AppUser? user;

  @override
  Stream<AppUser?> authStateChanges() => Stream.value(user);

  @override
  AppUser? get currentUser => user;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}

  String? updatedName; // what the Edit name sheet sent

  @override
  Future<void> updateDisplayName(String name) async => updatedName = name;

  String? resetEmail; // where the Forgot password sheet sent the link

  @override
  Future<void> sendPasswordReset(String email) async => resetEmail = email;
}

const sampleDestination = Destination(
  id: 'narangala',
  name: 'Narangala',
  country: 'Sri Lanka',
  region: 'Uva Province',
  continent: 'Asia',
  lat: 7.018,
  lng: 81.063,
  categories: ['nature', 'adventure'],
  collections: ['remote-escapes'],
  featured: true,
  shortDescription: '',
  overview: 'A quiet mountain in the Uva hills.',
  whyHiddenGem: 'Few visitors make it this far.',
  travelInfo: TravelInfo(
    bestTime: 'February–September',
    gettingThere: '',
    language: '',
    currency: '',
  ),
  photo: Photo(
    url: 'https://example.com/narangala.jpg',
    author: 'Test',
    licence: 'Unsplash License',
  ),
);

const sampleExperience = Experience(
  id: 'summit-sunrise',
  title: 'Summit sunrise hike',
  category: 'adventure',
  duration: '3–5 hours',
  description: 'Start before dawn to reach the top for sunrise.',
  photo: Photo(
    url: 'https://example.com/sunrise.jpg',
    author: 'Tester',
    licence: 'CC BY-SA 4.0',
  ),
);

/// Stands in for Firestore in tests: always returns [sampleDestination]
/// and its one [sampleExperience].
class FakeDestinationRepository implements DestinationRepository {
  @override
  Stream<List<Destination>> watchAll() => Stream.value([sampleDestination]);

  @override
  Stream<Destination?> watchById(String id) => Stream.value(sampleDestination);

  @override
  Stream<List<Experience>> watchExperiences(String destinationId) =>
      Stream.value(const [sampleExperience]);
}

/// Every load fails, as if Firestore couldn't be reached and nothing was cached.
class FailingDestinationRepository extends FakeDestinationRepository {
  @override
  Stream<List<Destination>> watchAll() => Stream.error(
    FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
  );
}

/// A trip 10 days from now, so it always shows under Upcoming.
final sampleTrip = Trip(
  id: 'hill-escape',
  title: 'Hill escape',
  destinationId: 'narangala',
  destinationName: 'Narangala',
  country: 'Sri Lanka',
  photoUrl: 'https://example.com/narangala.jpg',
  startDate: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 10)),
  endDate: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 16)),
);

/// Stands in for Firestore trips in tests: keeps them in a list and sends
/// the new list after every change, like Firestore snapshots.
class FakeTripRepository implements TripRepository {
  FakeTripRepository([List<Trip>? initial])
    : trips = List.of(initial ?? [sampleTrip]);

  final List<Trip> trips;
  final _changes = StreamController<List<Trip>>.broadcast();

  void _changed() => _changes.add(List.of(trips));

  @override
  Stream<List<Trip>> watchTrips(String uid) async* {
    yield List.of(trips);
    yield* _changes.stream;
  }

  @override
  String addTrip(String uid, Trip trip) {
    trips.add(trip);
    _changed();
    return 'new-trip';
  }

  @override
  void updateTrip(String uid, Trip trip) {}

  @override
  void setVisited(String uid, String tripId, bool visited) {
    final index = trips.indexWhere((trip) => trip.id == tripId);
    trips[index] = trips[index].withVisited(visited);
    _changed();
  }

  @override
  void deleteTrip(String uid, String tripId) {
    trips.removeWhere((trip) => trip.id == tripId);
    _changed();
  }
}

/// Stands in for the activities subcollection: every trip starts empty.
class FakeActivityRepository implements ActivityRepository {
  final activities = <Activity>[];

  @override
  Stream<List<Activity>> watchActivities(String uid, String tripId) =>
      Stream.value(activities);

  @override
  String addActivity(String uid, String tripId, Activity activity) {
    activities.add(activity);
    return 'new-activity';
  }

  @override
  void updateActivity(String uid, String tripId, Activity activity) {}

  @override
  void deleteActivity(String uid, String tripId, String activityId) =>
      activities.removeWhere((activity) => activity.id == activityId);
}

/// Stands in for the saved subcollection. Unlike the other fakes it sends a
/// new list after every change, so hearts update live like with Firestore.
class FakeSavedRepository implements SavedRepository {
  FakeSavedRepository([List<SavedItem> initial = const []])
    : items = List.of(initial);

  final List<SavedItem> items;
  final _changes = StreamController<List<SavedItem>>.broadcast();

  @override
  Stream<List<SavedItem>> watchSaved(String uid) async* {
    yield List.of(items);
    yield* _changes.stream;
  }

  @override
  void save(String uid, SavedItem item) {
    items.insert(0, item); // newest first
    _changes.add(List.of(items));
  }

  @override
  void remove(String uid, String itemId) {
    items.removeWhere((item) => item.id == itemId);
    _changes.add(List.of(items));
  }
}

/// Stands in for the suggestions subcollection, live like the saved fake.
class FakeSuggestionRepository implements SuggestionRepository {
  FakeSuggestionRepository([List<Suggestion> initial = const []])
    : items = List.of(initial);

  final List<Suggestion> items;
  final _changes = StreamController<List<Suggestion>>.broadcast();

  void _changed() => _changes.add(List.of(items));

  @override
  Stream<List<Suggestion>> watchSuggestions(String uid) async* {
    yield List.of(items);
    yield* _changes.stream;
  }

  @override
  String addSuggestion(String uid, Suggestion suggestion) {
    items.insert(0, suggestion); // newest first
    _changed();
    return 'new-suggestion';
  }

  @override
  void updateSuggestion(String uid, Suggestion suggestion) {
    final index = items.indexWhere((s) => s.id == suggestion.id);
    if (index != -1) items[index] = suggestion;
    _changed();
  }

  @override
  void deleteSuggestion(String uid, String suggestionId) {
    items.removeWhere((s) => s.id == suggestionId);
    _changed();
  }
}

final pendingSuggestion = Suggestion(
  id: 'ella',
  placeName: 'Ella Rock trail',
  country: 'Sri Lanka',
  category: 'nature',
  description: 'A hike through tea fields to a cliff-top view.',
  whySpecial: "Most visitors stop at Little Adam's Peak.",
  sentAt: DateTime(2026, 12, 1),
);

final addedSuggestion = Suggestion(
  id: 'berat',
  placeName: 'Berat old town',
  country: 'Albania',
  category: 'culture',
  description: 'Ottoman houses stacked up the hillside.',
  whySpecial: "Far fewer visitors than Albania's coast.",
  status: SuggestionStatus.added,
  reviewNote: 'Thanks! Berat old town is now live on Discover.',
  sentAt: DateTime(2026, 11, 18),
);

/// Stands in for users/{uid}.interests. With no list it stays "loading",
/// so Discover shows no Picked for you section and older tests see the
/// same layout as before.
class FakeInterestsRepository implements InterestsRepository {
  FakeInterestsRepository([this.items]);

  List<String>? items; // null = not loaded yet
  final _changes = StreamController<List<String>>.broadcast();

  @override
  Stream<List<String>> watchInterests(String uid) async* {
    final current = items;
    if (current != null) yield current;
    yield* _changes.stream;
  }

  @override
  void setInterests(String uid, List<String> interests) {
    items = interests;
    _changes.add(interests);
  }
}

Future<void> pumpApp(
  WidgetTester tester,
  AppUser? user, {
  FakeSavedRepository? saved,
  FakeAuthRepository? auth,
  FakeTripRepository? trips,
  DestinationRepository? destinations,
  FakeSuggestionRepository? suggestions,
  FakeInterestsRepository? interests,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // No automatic retries in tests, so an error stays on screen.
      retry: (retryCount, error) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(
          auth ?? FakeAuthRepository(user),
        ),
        destinationRepositoryProvider.overrideWithValue(
          destinations ?? FakeDestinationRepository(),
        ),
        tripRepositoryProvider.overrideWithValue(trips ?? FakeTripRepository()),
        activityRepositoryProvider.overrideWithValue(FakeActivityRepository()),
        savedRepositoryProvider.overrideWithValue(
          saved ?? FakeSavedRepository(),
        ),
        suggestionRepositoryProvider.overrideWithValue(
          suggestions ?? FakeSuggestionRepository(),
        ),
        interestsRepositoryProvider.overrideWithValue(
          interests ?? FakeInterestsRepository(),
        ),
        // Always online in these tests (no real network plugin here).
        isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      ],
      child: const OffPathApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Signed-out user is sent to Login', (tester) async {
    await pumpApp(tester, null);

    expect(find.text('Welcome back, traveller'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('Login password can be shown and hidden', (tester) async {
    await pumpApp(tester, null);

    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });
  group('Forgot password', () {
    testWidgets('needs an email before sending', (tester) async {
      final auth = FakeAuthRepository(null);
      await pumpApp(tester, null, auth: auth);

      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset your password'), findsOneWidget);

      await tester.tap(find.text('Send reset link'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email.'), findsOneWidget);
      expect(auth.resetEmail, isNull);
    });

    testWidgets('sends the link to the email typed on Login', (tester) async {
      final auth = FakeAuthRepository(null);
      await pumpApp(tester, null, auth: auth);

      // Typed on the Login form, then carried into the sheet.
      await tester.enterText(
        find.byType(TextFormField).first,
        'traveller@example.com',
      );
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send reset link'));
      await tester.pumpAndSettle();

      expect(auth.resetEmail, 'traveller@example.com');
      expect(find.text('Reset your password'), findsNothing); // sheet closed
      expect(
        find.textContaining('a reset link is on its way'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Signed-in user sees Discover and can switch tabs', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
    );

    expect(find.text('Featured hidden gems'), findsOneWidget);
    // The featured card is on screen (the "All" list below is built lazily,
    // only when scrolled into view).
    expect(find.text('Narangala'), findsWidgets);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsWidgets); // app bar + tab label

    // Searching by country finds the destination…
    await tester.enterText(find.byType(TextField), 'sri lanka');
    await tester.pumpAndSettle();
    expect(find.text('1 destination'), findsOneWidget);

    // …and a search with no matches shows the empty state.
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets('Tapping a destination opens its details and tabs', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
    );

    // Open the featured card on Discover.
    await tester.tap(find.byType(DestinationCard).first);
    await tester.pumpAndSettle();

    // Overview tab: header credit and the hidden-gem card.
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Photo: Test · Unsplash License'), findsOneWidget);
    expect(find.text("Why it's a hidden gem"), findsOneWidget);

    // Experiences tab: the experience and its photo credit.
    await tester.tap(find.text('Experiences'));
    await tester.pumpAndSettle();
    expect(find.text('Summit sunrise hike'), findsOneWidget);
    expect(find.text('Photo: Tester · CC BY-SA 4.0'), findsOneWidget);
  });

  testWidgets('My trips shows the signed-in user\'s trips', (tester) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
    );

    // Profile tab → My trips.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('1 upcoming'), findsOneWidget); // row subtitle
    await tester.tap(find.text('My trips'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Hill escape'), findsOneWidget);
    expect(find.text('New trip'), findsOneWidget); // the floating button
  });

  testWidgets('Add to trip opens the form and checks required fields', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
    );

    // Destination Details → Add to trip.
    await tester.tap(find.byType(DestinationCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to trip'));
    await tester.pumpAndSettle();

    // The form opens with the destination already chosen.
    expect(find.text('New trip'), findsOneWidget);
    expect(find.text('Narangala, Sri Lanka'), findsWidgets);

    // Saving with no name or dates shows both errors and stays open.
    await tester.tap(find.text('Save trip'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a trip name.'), findsOneWidget);
    expect(find.text('Choose your trip dates.'), findsOneWidget);
    expect(find.text('New trip'), findsOneWidget);
  });

  /// Signs in, then opens Profile → My trips → Hill escape.
  Future<void> openSampleTrip(WidgetTester tester) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My trips'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hill escape'));
    await tester.pumpAndSettle();
  }

  testWidgets('A custom activity needs a title', (tester) async {
    await openSampleTrip(tester);

    // Trip details opens on Day 1, which has nothing planned yet.
    expect(find.text('Nothing planned for this day'), findsOneWidget);
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();

    // The sheet offers both ways to add.
    expect(find.text('From experiences'), findsOneWidget);
    await tester.tap(find.text('Custom activity'));
    await tester.pumpAndSettle();

    // Saving an empty form shows the error and stays open.
    expect(find.text('New activity'), findsOneWidget);
    await tester.tap(find.text('Save activity'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter an activity title.'), findsOneWidget);
  });

  testWidgets('Picking an experience fills in the activity form', (
    tester,
  ) async {
    await openSampleTrip(tester);
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('From experiences'));
    await tester.pumpAndSettle();

    expect(find.text('Choose an experience'), findsOneWidget);
    await tester.tap(find.text('Summit sunrise hike'));
    await tester.pumpAndSettle();

    // The form shows the linked experience and uses its title.
    expect(find.text('LINKED EXPERIENCE'), findsOneWidget);
    expect(find.text('Summit sunrise hike'), findsWidgets);
  });

  testWidgets('Tapping the heart saves and unsaves a destination', (
    tester,
  ) async {
    final saved = FakeSavedRepository();
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
      saved: saved,
    );

    // Heart on the featured Narangala card.
    await tester.tap(find.byTooltip('Save').first);
    await tester.pumpAndSettle();
    expect(saved.items.single.id, 'destination_narangala');
    expect(find.byTooltip('Remove from saved'), findsWidgets);

    // Tap again: removed.
    await tester.tap(find.byTooltip('Remove from saved').first);
    await tester.pumpAndSettle();
    expect(saved.items, isEmpty);
  });

  group('Saved tab', () {
    const user = AppUser(
      uid: 'test',
      email: 'test@offpath.app',
      displayName: 'Test',
    );

    testWidgets('shows the empty state when nothing is saved', (tester) async {
      await pumpApp(tester, user);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      expect(find.text('Nothing saved yet'), findsOneWidget);
      expect(find.text('Explore hidden gems'), findsOneWidget);
    });

    testWidgets('lists saved items and filters them', (tester) async {
      final saved = FakeSavedRepository([
        SavedItem.fromExperience(sampleDestination, sampleExperience),
        SavedItem.fromDestination(sampleDestination),
      ]);
      await pumpApp(tester, user, saved: saved);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      expect(find.text('All (2)'), findsOneWidget);
      expect(find.text('Narangala'), findsOneWidget); // destination row
      expect(find.text('Summit sunrise hike'), findsOneWidget);
      expect(find.text('Experience · Narangala'), findsOneWidget);

      // Experiences filter: the destination row disappears.
      await tester.tap(find.text('Experiences (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Narangala'), findsNothing);
      expect(find.text('Summit sunrise hike'), findsOneWidget);
    });

    testWidgets('unsaving shows Undo, which puts the item back', (
      tester,
    ) async {
      final saved = FakeSavedRepository([
        SavedItem.fromDestination(sampleDestination),
      ]);
      await pumpApp(tester, user, saved: saved);

      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Remove from saved'));
      await tester.pumpAndSettle();
      expect(saved.items, isEmpty);
      expect(find.text('Removed from Saved'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(saved.items.single.id, 'destination_narangala');
      expect(find.text('Narangala'), findsOneWidget);
    });
  });

  group('Profile hub', () {
    const user = AppUser(
      uid: 'test',
      email: 'test@offpath.app',
      displayName: 'Test User',
    );

    testWidgets('shows initials and the trip, visited and saved counts', (
      tester,
    ) async {
      final saved = FakeSavedRepository([
        SavedItem.fromDestination(sampleDestination),
      ]);
      await pumpApp(tester, user, saved: saved);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('TU'), findsOneWidget); // avatar initials
      expect(find.text('Test User'), findsOneWidget);
      // 1 trip, 0 visited, 1 saved.
      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('Edit name checks the field and saves the new name', (
      tester,
    ) async {
      final auth = FakeAuthRepository(user);
      await pumpApp(tester, user, auth: auth);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit name'));
      await tester.pumpAndSettle();

      // Empty name: error, nothing saved.
      await tester.enterText(find.byType(TextFormField), '');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name.'), findsOneWidget);
      expect(auth.updatedName, isNull);

      // Valid name: saved, sheet closes.
      await tester.enterText(find.byType(TextFormField), 'Esandi');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(auth.updatedName, 'Esandi');
      expect(find.text('Name updated'), findsOneWidget);
    });
  });

  testWidgets('Answering "Did you go?" marks a past trip as visited', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pastTrip = Trip(
      id: 'old-town',
      title: 'Old town walk',
      destinationId: 'narangala',
      destinationName: 'Narangala',
      country: 'Sri Lanka',
      photoUrl: '',
      startDate: today.subtract(const Duration(days: 20)),
      endDate: today.subtract(const Duration(days: 17)),
    );
    final trips = FakeTripRepository([pastTrip]);
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
      trips: trips,
    );

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My trips'));
    await tester.pumpAndSettle();

    // Not answered yet: the question shows.
    expect(find.text('Did you go?'), findsOneWidget);

    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(trips.trips.single.visited, isTrue);
    expect(find.text('Visited'), findsOneWidget); // the chip
    expect(find.text('Did you go?'), findsNothing);
  });

  testWidgets('Discover shows an error with Try again when loading fails', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
      destinations: FailingDestinationRepository(),
    );

    expect(find.text("Couldn't load destinations"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  group('Suggest a gem', () {
    const user = AppUser(
      uid: 'test',
      email: 'test@offpath.app',
      displayName: 'Test',
    );

    Future<void> openMySuggestions(
      WidgetTester tester,
      FakeSuggestionRepository fake,
    ) async {
      await pumpApp(tester, user, suggestions: fake);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My suggestions'));
      await tester.pumpAndSettle();
    }

    testWidgets('lists suggestions with their status and filters them', (
      tester,
    ) async {
      await openMySuggestions(
        tester,
        FakeSuggestionRepository([pendingSuggestion, addedSuggestion]),
      );

      expect(find.text('Ella Rock trail'), findsOneWidget);
      expect(find.text('Berat old town'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget); // status chip

      await tester.tap(find.text('Added 1'));
      await tester.pumpAndSettle();
      expect(find.text('Ella Rock trail'), findsNothing);
      expect(find.text('Berat old town'), findsOneWidget);
    });

    testWidgets('an empty suggestion shows errors and is not sent', (
      tester,
    ) async {
      final fake = FakeSuggestionRepository();
      await openMySuggestions(tester, fake);
      expect(find.text('Share a hidden gem'), findsOneWidget);

      await tester.tap(find.text('Suggest a gem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send suggestion'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter the place name.'), findsOneWidget);
      expect(find.text('Choose a category.'), findsOneWidget);
      expect(fake.items, isEmpty);
    });

    testWidgets('a reviewed suggestion shows the note and cannot be edited', (
      tester,
    ) async {
      await openMySuggestions(
        tester,
        FakeSuggestionRepository([pendingSuggestion, addedSuggestion]),
      );

      await tester.tap(find.text('Berat old town'));
      await tester.pumpAndSettle();

      expect(
        find.text('Thanks! Berat old town is now live on Discover.'),
        findsOneWidget,
      );
      expect(find.byTooltip('Edit'), findsNothing);
    });

    testWidgets('deleting a pending suggestion asks first, then removes it', (
      tester,
    ) async {
      final fake = FakeSuggestionRepository([pendingSuggestion]);
      await openMySuggestions(tester, fake);

      await tester.tap(find.text('Ella Rock trail'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Edit'), findsOneWidget); // pending: editable

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete')); // menu item
      await tester.pumpAndSettle();
      expect(find.text('Delete this suggestion?'), findsOneWidget);

      await tester.tap(find.text('Delete')); // dialog button
      await tester.pumpAndSettle();
      expect(fake.items, isEmpty);
      expect(find.text('Share a hidden gem'), findsOneWidget); // back, empty
    });
  });

  group('Picked for you', () {
    const user = AppUser(
      uid: 'test',
      email: 'test@offpath.app',
      displayName: 'Test',
    );

    testWidgets('first-time card saves interests and shows picks', (
      tester,
    ) async {
      final interests = FakeInterestsRepository(const []);
      await pumpApp(tester, user, interests: interests);

      expect(find.text('What do you love?'), findsOneWidget);
      await tester.tap(find.widgetWithText(InterestChip, 'Adventure'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show my picks'));
      await tester.pumpAndSettle();

      expect(interests.items, ['adventure']);
      expect(find.text('Picked for you'), findsOneWidget);
      expect(find.text('Because you like Adventure'), findsOneWidget);
    });

    testWidgets('matching places appear with the reason', (tester) async {
      await pumpApp(
        tester,
        user,
        interests: FakeInterestsRepository(['nature', 'food']),
      );

      expect(find.text('Picked for you'), findsOneWidget);
      expect(find.text('Because you like Nature and Food'), findsOneWidget);
      expect(find.text('What do you love?'), findsNothing);
    });

    testWidgets('Travel interests sheet in Profile saves the choice', (
      tester,
    ) async {
      final interests = FakeInterestsRepository(const []);
      await pumpApp(tester, user, interests: interests);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Travel interests'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(InterestChip, 'Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(interests.items, ['food']);
      expect(find.text('Travel interests saved'), findsOneWidget);
    });
  });

  testWidgets('a collection tile opens its hidden gems', (tester) async {
    await pumpApp(
      tester,
      const AppUser(
        uid: 'test',
        email: 'test@offpath.app',
        displayName: 'Test',
      ),
    );

    // sampleDestination (Narangala) is in 'remote-escapes'.
    // The tile sits low on the small test screen, so scroll to it first.
    await tester.ensureVisible(find.text('Remote escapes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remote escapes'));
    await tester.pumpAndSettle();

    expect(find.text('1 hidden gem'), findsOneWidget);
    expect(find.text('Narangala'), findsOneWidget);
  });
}
