# OffPath

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/images/logo_white.png">
    <img src="assets/images/logo.png" alt="OffPath" width="260">
  </picture>
</p>

<p align="center">
  <b>Discover hidden gems, plan your trips and keep your travel plans accessible, even when you're offline.</b><br>
  Flutter · Firebase · Android
</p>

---

## About OffPath

OffPath is a travel app designed for people who enjoy exploring places beyond the usual tourist destinations. Instead of focusing on popular attractions, it helps travellers discover lesser-known places around the world, along with local experiences, useful travel information and a little insight into what makes each destination special.

Users can save their favourite destinations, organise trips with day-by-day itineraries and even suggest new hidden gems for the OffPath team to review.

One of the main things about OffPath is that it works offline. Destinations and other content that users have already accessed remain available without an internet connection. Users can also create or update their trips while offline, and their changes will automatically sync once they reconnect.

Developed for **CI6330 Mobile Application Development (Coursework 2, Travel/Tourism).**

## Features

- **Discover:** Explore destinations recommended based on your travel interests, featured hidden gems and curated collections such as Underrated Nature, Remote Escapes, Cultural Heritage, Hidden Villages and Local Food.
- **Explore:** Browse and search destinations using category filters and accent-insensitive search.
- **Destination Details:** Get an overview of each destination, find out why it's considered a hidden gem, explore local experiences, view travel information and open the location in Maps.
- **My Trips:** Create, edit and delete trips, view upcoming trip countdowns, revisit past trips and mark destinations as visited.
- **Itinerary:** Plan activities for each day of your trip. Add experiences from destinations or create your own activities, with optional times arranged in a timeline.
- **Saved:** Keep favourite destinations and experiences in one place, filter saved items and undo accidental removals.
- **Suggest a Gem:** Share a lesser-known destination with the OffPath team and follow its review status, from Pending to Added or Not Added.
- **Profile:** Update your display name and travel interests, and keep track of your trips, visited places and saved items.
- **Offline Access and Sync:** Continue using the app without an internet connection. Changes made offline are saved locally and synced automatically when you're back online. An offline status banner keeps you informed about the connection and sync progress.
- **Accounts:** Create an account, log in and reset a forgotten password through email.
- **Dark Mode:** Automatically follows the device's appearance settings, with an adaptive app icon.

## Screenshots

|                        Discover                        |                    Destination Details                    |                      Trip Itinerary                     |
| :----------------------------------------------------: | :-------------------------------------------------------: | :-----------------------------------------------------: |
| <img src="docs/screenshots/discover.png" width="220"> |   <img src="docs/screenshots/details.png" width="220">   | <img src="docs/screenshots/itinerary.png" width="220"> |
|                        **Saved**                       |                     **My Suggestions**                    |                       **Offline**                       |
|   <img src="docs/screenshots/saved.png" width="220">  | <img src="docs/screenshots/suggestions.png" width="220"> |  <img src="docs/screenshots/offline.png" width="220">  |

## Technology Stack

| Area             | Technology                                                                                                                  |
| ---------------- | --------------------------------------------------------------------------------------------------------------------------- |
| Framework        | Flutter (Dart), targeting Android                                                                                           |
| Backend          | Firebase Authentication (email/password) and Cloud Firestore                                                                |
| Offline Support  | Firestore offline persistence (unlimited cache) and `cached_network_image` disk cache                                       |
| State Management | Riverpod 3 (`Notifier`, `StreamProvider`, `family`, `autoDispose`), without `setState`                                      |
| Navigation       | go_router (bottom-tab shell and pushed routes)                                                                              |
| Other Packages   | `connectivity_plus` (connection status), `url_launcher` (Open in Maps), `intl` (dates), `flutter_launcher_icons` (app icon) |
| Security         | Firestore security rules defined in `firestore.rules`                                                                       |

### Security

Firestore security rules help protect user and application data:

- Signed-in users can read destination information.
- Only the admin can make changes to destinations.
- Users can only access and modify their own trips, saved items and suggestions.
- Suggestion statuses can only be updated by the OffPath team.

## Architecture

OffPath uses the **Model-View-ViewModel (MVVM)** architecture, supported by a repository layer. This keeps the application organised and separates the user interface from the underlying data and business logic.

The project is structured as follows:

```text
lib/
  core/        Shared components such as themes, routing, network
               connectivity, sync banners, errors, utilities and
               reusable widgets.

  data/        Application models (Destination, Trip, Activity,
               SavedItem, Suggestion...) and repositories.

  features/    Separate folders for each feature, including auth,
               discover, explore, destination, trips, itinerary,
               saved, suggestions, interests, collections and profile.
               Each feature contains its screens and providers/Notifiers.
```

The main parts of the architecture work together as follows:

- **Views:** Flutter widgets responsible for displaying information and responding to user actions.
- **ViewModels:** Riverpod providers and Notifiers that manage application and UI state.
- **Repositories:** Handle communication with Firebase. Screens do not access Firestore directly, making it easier to test the application using fake repositories.

The application also follows an offline-first approach when handling changes. Updates are written to Firestore's local cache immediately and queued for the server. This means users do not have to wait for an internet connection to create, edit or delete their data.

## Getting Started

To run OffPath locally, you'll need:

- Flutter SDK (stable version)
- Android Studio or another suitable Flutter development environment
- An Android emulator or physical Android device

Clone the repository and install the required dependencies:

```bash
git clone https://github.com/Esandi-29/OffPath.git
cd OffPath
flutter pub get
flutter run
```

The Firebase configuration files (`android/app/google-services.json` and `lib/firebase_options.dart`) are included in the project. This allows the application to connect to the OffPath Firebase project without requiring additional configuration.

## Testing

Automated tests can be run using:

```bash
flutter test
```

The project includes **95 automated unit and widget tests** covering areas such as:

- Input validation and data models.
- Date handling and trip-related logic.
- Destination recommendations.
- Offline banner behaviour.
- Write-error handling.
- Main application screens using fake repositories.

There are also **10 manual test cases** documented in the project report. These cover CRUD operations, validation, offline synchronisation, error handling and password reset functionality, with supporting evidence included.

## Download

The signed release APK is available here:

[**OffPath v1.0 APK**]([RELEASE_LINK_HERE](https://drive.google.com/file/d/1yWFkxPxvYtUcydXUI_wWtMjKJHwdixWE/view?usp=sharing))

## Versions

| Version | Milestone                                                                                                                    |
| ------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `v0.5`  | Core CRUD functionality and offline support for trips, itineraries, saved items and profiles.                                |
| `v0.9`  | Feature freeze, including Suggest a Gem, Picked for You, collections, forgot password and Open in Maps.                      |
| `v1.0`  | Final release, including automated tests, state management refactoring (removing `setState`), app icon, logo and signed APK. |

## Credits

Destination and experience images used in OffPath are sourced from Wikimedia Commons, Pexels and Unsplash. Image authors and licence information are credited within the application.

---

**Esandi Arambepola**<br>
CI6330 Mobile Application Development<br>
2026