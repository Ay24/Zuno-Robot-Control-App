# ZUNO Hospital Robot Control App

A cross-platform **Flutter** & **Firebase** mobile/web control application for managing and interacting with the **ZUNO** hospital assistant robot.

## Features

- **Real-Time Robot Control & Telemetry**: Connects to Firebase Realtime Database to monitor status and dispatch commands to the ZUNO robot.
- **Authentication**: Secure staff login powered by Firebase Authentication (Email/Password).
- **Cross-Platform**: Targets Android, iOS, and Web from a single Flutter/Dart codebase.

## Tech Stack

- **Framework**: Flutter (Dart)
- **Backend / Cloud**: Firebase Authentication, Firebase Realtime Database

## Firebase Setup

1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Register your Android/iOS app and place `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) in the respective platform directory (git-ignored).
3. Enable **Email/Password** under Authentication > Sign-in method.
4. Create a **Realtime Database** and configure production security rules.

## Getting Started

```bash
flutter pub get
flutter run
```
