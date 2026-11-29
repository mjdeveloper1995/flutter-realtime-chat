<div align="center">

# 💬 Flutter Realtime Chat

**A production-style real-time chat app built with Flutter, Firebase, Clean Architecture and BLoC.**

[![CI](https://github.com/mjdeveloper1995/flutter-realtime-chat/actions/workflows/ci.yml/badge.svg)](https://github.com/mjdeveloper1995/flutter-realtime-chat/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.35-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-backend-FFCA28?logo=firebase&logoColor=black)
![License](https://img.shields.io/badge/license-MIT-7c3aed)

</div>

> 🚧 **Work in progress.** Built in small, reviewed pull requests. See the roadmap below.

## ✨ Features

| Status | Feature |
| :---: | --- |
| ✅ | Brand theme with light and dark mode |
| ✅ | Clean Architecture skeleton, DI, routing, CI |
| ⏳ | Email and Google sign-in (Firebase Auth) |
| ⏳ | User list and 1:1 real-time chat (Cloud Firestore) |
| ⏳ | Typing indicator, online status, read receipts |
| ⏳ | Image messages (Firebase Storage) |
| ⏳ | Push notifications (FCM) |

## 🏗️ Architecture

```
lib/
├── core/            # DI, routing, theme: shared across features
│   ├── di/
│   ├── router/
│   └── theme/
└── features/
    ├── auth/        # data / domain / presentation
    ├── chat/        # data / domain / presentation
    └── home/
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

Firebase setup steps will be added with the auth feature.

## ✅ Quality

```bash
flutter analyze
flutter test
```

Both run on every pull request through GitHub Actions.

## 👋 About the author

Built by **[Mayur Jain](https://github.com/mjdeveloper1995)**, Senior Mobile Application Developer with 10+ years in Android and Flutter.

**Need an app like this, with chat, calling or live streaming?**
[Website](https://mayur-bio.web.app) · [LinkedIn](https://www.linkedin.com/in/mayurjain-mobile) · [Email](mailto:mjdeveloper.ind@gmail.com)

## 📄 License

[MIT](LICENSE)
