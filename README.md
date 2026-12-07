<p align="center"> <picture> <source media="(prefers-color-scheme: dark)" srcset="assets/images/logo_white.png"> <img src="assets/images/logo.png" alt="OffPath" width="260"> </picture> </p> <p align="center"> <b>Discover hidden-gem destinations, plan trips day by day, and keep everything with you offline.</b><br> Flutter · Firebase · Android </p>
About

OffPath is a travel app for people who want to go beyond the usual tourist trail. It showcases lesser-known destinations around the world, each with local experiences, travel information and a short note on why it's a hidden gem. Travellers can save places, plan trips with a day-by-day itinerary, and suggest new hidden gems for the OffPath team to review.

The app is built offline-first: everything a traveller has opened or created stays available without a connection, and changes made offline sync automatically when the device reconnects.

Built for CI6330 Mobile Application Development (Coursework 2, Travel/Tourism).

Features
Discover: "Picked for you" recommendations from your travel interests, featured hidden gems and curated collections (Underrated nature, Remote escapes, Cultural heritage, Hidden villages, Local food).
Explore: search all destinations with accent-insensitive search and category filters.
Destination details: overview, why it's a hidden gem, travel info, local experiences and Open in Maps.
My trips: create, edit and delete trips, with countdowns, past trips and "Did you go?" visited tracking.
Itinerary: add activities from a destination's experiences or your own, by day and optional time, on a timeline that sorts itself.
Saved: save destinations and experiences, filter them, and undo an unsave.
Suggest a Gem: send a hidden gem to the OffPath team and follow its status (Pending → Added / Not added) live.
Profile: edit display name, travel interests, trip/visited/saved counts.
Offline and sync: offline banner (offline → syncing → all changes synced), offline create, edit and delete, cached photos, and friendly messages when the server rejects a change.
Accounts: register, log in, forgot password (reset by email).
Dark mode that follows the device setting, and an adaptive app icon.
Screenshots
Discover	Destination details	Trip itinerary
<img src="docs/screenshots/discover.png" width="220">	<img src="docs/screenshots/details.png" width="220">	<img src="docs/screenshots/itinerary.png" width="220">
Saved	My suggestions	Offline
<img src="docs/screenshots/saved.png" width="220">	<img src="docs/screenshots/suggestions.png" width="220">	<img src="docs/screenshots/offline.png" width="220">
Tech stack
Area	Choice
Framework	Flutter (Dart), Android target
Backend	Firebase Authentication (email/password), Cloud Firestore
Offline	Firestore offline persistence (unlimited cache) + cached_network_image disk cache
State management	Riverpod 3 (Notifier, StreamProvider, family, autoDispose): no setState
Navigation	go_router (bottom-tab shell + pushed routes)
Other packages	connectivity_plus (online/offline), url_launcher (Open in Maps), intl (dates), flutter_launcher_icons (app icon)
Security	Firestore security rules in firestore.rules: signed-in users can read destinations, only the admin can change them, each user can only read and write their own trips, saved items and suggestions, and a suggestion's status can only be set by the team
Architecture

OffPath follows MVVM with a repository layer:

lib/
core/        shared building blocks: theme, router, network (connectivity, sync banner),
errors, utils (validators, shared notifiers), reusable widgets
data/        models (Destination, Trip, Activity, SavedItem, Suggestion…)
repositories: one interface + Firestore implementation per feature
features/    one folder per feature (auth, discover, explore, destination, trips,
itinerary, saved, suggestions, interests, collections, profile)
containing its screens (Views) and providers / Notifiers (ViewModels)
Views are Flutter widgets that only draw state and send user actions.
ViewModels are Riverpod providers and Notifiers that hold UI and app state.
Repositories are the only code that talks to Firebase, so screens never call Firestore directly, and tests swap in fake repositories.

Writes are offline-first: they go to Firestore's local cache immediately and are queued for the server; the UI never waits on the network for them.

Getting started

Requirements: Flutter SDK (stable) and an Android emulator or device.

bash
git clone https://github.com/Esandi-29/OffPath.git
cd OffPath
flutter pub get
flutter run

The Firebase configuration (android/app/google-services.json, lib/firebase_options.dart) is included, so the app connects to the OffPath Firebase project without extra setup.

Testing
bash
flutter test

95 automated unit and widget tests cover validators, models, date and trip logic, recommendations, offline banner behaviour, write-error handling and the main screens (using fake repositories). 10 manual test cases (CRUD, validation, offline sync, error handling, password reset) are documented with evidence in the project report.

Download

The signed release APK is available here: OffPath v1.0 APK

Versions
Tag	Milestone
v0.5	Core CRUD and offline (trips, itinerary, saved, profile)
v0.9	Feature freeze: Suggest a Gem, Picked for you, collections, forgot password, Open in Maps
v1.0	Release: tests, state refactor (no setState), app icon and logo, signed APK
Credits

Destination and experience photos are from Wikimedia Commons, Pexels and Unsplash. Each photo's author and licence is credited inside the app.

Esandi Arambepola · CI6330 Mobile Application Development · 2026