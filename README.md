# Chat App (Flutter + Firebase)

A simple one-to-one chat app built with Flutter and Firebase (Auth +
Cloud Firestore). Sign up with email/password, see who is online, tap a
user and start chatting.

## Features

- Email/password sign up and login (Firebase Auth)
- Online/offline presence (`isOnline` + `lastSeen` in Firestore)
- One-to-one realtime chat (Firestore stream, newest first)
- Server timestamps on messages so ordering is the same on every device

## Project structure

- `lib/main.dart` — Firebase init + named routes (`/login`, `/signup`, `/home`)
- `lib/screens/login_screen.dart`, `lib/screens/signup_screen.dart` — auth UI
- `lib/home_screen.dart` — user list; tap a user to open the chat
- `lib/screens/chat_screen.dart` — chat thread (messages stream + send box)
- `lib/services/auth_service.dart` — sign up / login / logout + presence
- `lib/models/user.dart` — `UserModel` (Firestore `users` document)

## Setup

1. Install Flutter (3.12+), then `flutter pub get`.
2. Generate the Firebase config (it is gitignored, so a fresh clone has
   none — the app does not compile without it):

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   This creates `lib/firebase_options.dart` and the platform config files
   (`google-services.json`, `GoogleService-Info.plist` — also gitignored).
3. In the Firebase console, enable **Authentication → Email/Password**
   and create a **Firestore Database**.
4. Run it: `flutter run` (web, Android, iOS, desktop).

> Firestore rules are not in this repo — the database was created in test
> mode. Before any real use, lock the rules down so a user can only read
> the `users` collection and only read/write messages they send or receive.

## Tests

```bash
flutter test
```

- `test/auth_presence_test.dart` — 3 source checks (sign up saves the
  user online, no `print()` of user details in auth code, presence
  updates cannot block login/logout). `AuthService` needs Firebase
  mocks for real unit tests, which are not set up yet.
- `test/user_model_test.dart` — 6 unit tests for `UserModel.fromMap` /
  `toMap` (field mapping, safe defaults, wrong-typed fields falling back
  instead of crashing, document uid winning over a stored `uid` field,
  round-trip). These run without Firebase.
- The old template counter widget test was removed: the app has no
  counter, and widget tests need Firebase mocks (not set up yet).

## Known issues

- The chat query (`whereIn` on sender/receiver + `orderBy` timestamp)
  needs a Firestore composite index. The first time a chat opens,
  Firestore shows an error with a link to create it — follow the link
  once and it works.

## Changelog

### 2026-12-30

- Sign up now saves `isOnline: true`: a brand-new user goes straight to
  the home screen, so they no longer appear offline until their next
  login.
- Removed every `print()` from the auth service and login/signup
  screens — they leaked the email, uid and full `User` object to the
  device log, including in release builds.
- Presence updates are best-effort: a Firestore failure while marking
  the user online/offline can no longer fail a successful login or
  block sign-out.
- Tests: 6 → 9 (new `test/auth_presence_test.dart`).

### 2026-12-13

- `UserModel.fromMap` no longer crashes on a `users` document whose
  fields have the wrong type (e.g. a number typed into the Firestore
  console): name/email/isOnline are type-checked and fall back to safe
  defaults, text is trimmed, and the document id always wins over a
  stored `uid` field.
- The home screen user list now parses documents through `UserModel`
  instead of its own `as String?` / `as bool?` casts, so one malformed
  document cannot crash the whole list.
- Tests: 4 → 6 (wrong-typed fields, document-uid-wins + trimming).

### 2026-11-22

- Tapping a user on the home screen now opens the chat thread
  (`ChatScreen`) — before this, the tap only printed the name and the
  chat screen was unreachable dead code.
- Chat hardening: no more `currentUser!` crash if the session expires
  mid-chat, the message input controller is disposed, and messages use
  `FieldValue.serverTimestamp()` instead of the device clock.
- `UserModel.fromMap` now accepts both `Timestamp` and `DateTime` date
  values, so `toMap()` → `fromMap()` round-trips.
- New `test/user_model_test.dart` (4 tests); removed the stale template
  counter widget test.
- README rewritten: real setup steps, features, and structure.
