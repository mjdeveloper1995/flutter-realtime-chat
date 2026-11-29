<div align="center">

# 💬 Flutter Realtime Chat

**A production-style real-time chat app built with Flutter, Firebase, Clean Architecture and BLoC.**

[![CI](https://github.com/mjdeveloper1995/flutter-realtime-chat/actions/workflows/ci.yml/badge.svg)](https://github.com/mjdeveloper1995/flutter-realtime-chat/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.35-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-backend-FFCA28?logo=firebase&logoColor=black)
![License](https://img.shields.io/badge/license-MIT-7c3aed)

</div>

<p align="center">
  <img src="docs/screenshots/showcase.png" alt="Flutter Realtime Chat screens: sign in, people with presence, chat with typing, read receipts and photos, dark mode with push" width="100%"/>
</p>

## ✨ Features

| Status | Feature |
| :---: | --- |
| ✅ | Brand theme with light and dark mode |
| ✅ | Clean Architecture skeleton, DI, routing, CI |
| ✅ | Email sign-up and sign-in with friendly errors (Firebase Auth) |
| ✅ | People list with search, and 1:1 real-time chat (Cloud Firestore) |
| ✅ | Firestore security rules: only chat members can read or write |
| ✅ | Online status and last seen, typing indicator, read receipts (✓ / ✓✓) |
| ✅ | Photo messages from camera or gallery, full-screen zoom (Cloud Storage) |
| ✅ | Push notifications via a Cloud Function, tap to open the chat, in-app banner when the app is open |

## 📱 Screens

| Sign in | People | Chat | Dark chat | Push banner |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_sign_in.png" width="160"/> | <img src="docs/screenshots/02_people.png" width="160"/> | <img src="docs/screenshots/03_chat.png" width="160"/> | <img src="docs/screenshots/04_chat_dark.png" width="160"/> | <img src="docs/screenshots/05_people_dark_push.png" width="160"/> |

<details>
<summary>▶️ Quick tour (GIF)</summary>
<p align="center"><img src="docs/screenshots/demo.gif" width="300"/></p>
</details>

Screens are rendered from the real widgets with demo data (`flutter test screenshot --update-goldens`), so they always match the code.

## 🏗️ Architecture

```
lib/
├── core/            # shared across features
│   ├── di/          # get_it setup
│   ├── media/       # image picker abstraction
│   ├── push/        # FCM registration, foreground + tapped notifications
│   ├── router/
│   ├── session/     # sign-out (offline + unregister push first)
│   └── theme/
└── features/
    ├── auth/        # email auth: repository contract, Firebase impl, cubits, pages
    └── chat/        # people, chat, photos, presence: Firestore/Storage repo, cubits, pages
functions/           # Cloud Function: push on new message, stale-token cleanup
```

- **Presentation:** widgets + BLoC/Cubit (`flutter_bloc`)
- **Domain:** entities, repository contracts and use cases (pure Dart)
- **Data:** Firebase data sources and repository implementations
- **DI:** `get_it` · **Routing:** `go_router` · **Tests:** `flutter_test`, `bloc_test`, `mocktail`

## 🚀 Getting started

```bash
git clone https://github.com/mjdeveloper1995/flutter-realtime-chat.git
cd flutter-realtime-chat
flutter pub get
flutter run
```

### 🔥 Firebase setup

1. Create a project in the [Firebase console](https://console.firebase.google.com), enable **Authentication → Email/Password**, create a **Firestore Database**, and (on the Blaze plan) enable **Storage**.
2. Install the CLIs: `npm i -g firebase-tools` and `dart pub global activate flutterfire_cli`.
3. Run `firebase login`, then `flutterfire configure` in the project folder and pick your project.
   This replaces the placeholder `lib/firebase_options.dart` with your project's config.
4. Deploy the security rules: `firebase use --add` (pick your project), then `firebase deploy --only firestore:rules,storage`.
5. Deploy the push function: `cd functions && npm install && cd .. && firebase deploy --only functions`.
   - **iOS only:** in Xcode enable *Push Notifications* and *Background Modes → Remote notifications*, and upload an APNs key in Firebase → Project settings → Cloud Messaging.
6. `flutter run` on two devices or simulators, sign up with two accounts, and chat 🎉

> iOS needs a deployment target of 15.0 or higher (set it in `ios/Podfile` and Xcode).

Tests never touch Firebase: they use in-memory fake repositories.

### Firestore data model

```
users/{uid}                     name, nameLower, email, online, lastSeen, fcmTokens[]
chats/{uidA_uidB}               members, lastMessage, updatedAt, typing{uid}, lastRead{uid}
chats/{uidA_uidB}/messages/{id} senderId, text, imageUrl?, sentAt
Storage: chat_images/{uidA_uidB}/{uuid}.jpg
```

## ✅ Quality

```bash
flutter analyze
flutter test
```

Both run on every pull request through GitHub Actions, together with the Cloud Function's unit tests (`cd functions && npm test`).

## 👋 About the author

Built by **[Mayur Jain](https://github.com/mjdeveloper1995)**, Senior Mobile Application Developer with 10+ years in Android and Flutter.

**Need an app like this, with chat, calling or live streaming?**
[Website](https://mayur-bio.web.app) · [LinkedIn](https://www.linkedin.com/in/mayurjain-mobile) · [Email](mailto:mjdeveloper.ind@gmail.com)

## 📄 License

[MIT](LICENSE)
