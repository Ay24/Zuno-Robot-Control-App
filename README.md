# ZUNO Hospital Robot Control App

## Firebase Setup Steps

1. **Create a Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project (e.g., `zuno-hospital-robots`)

2. **Add an App to Firebase**
   - Register your Android/iOS app in the Firebase console
   - Download `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) and add to your project

3. **Enable Authentication**
   - In Firebase Console, go to Authentication > Sign-in method
   - Enable Email/Password

4. **Enable Realtime Database**
   - Go to Realtime Database > Create Database
   - Start in test mode (for development)
   - Set rules as needed for production

5. **Add firebase_options.dart**
   - Run `flutterfire configure` in your project root to generate `firebase_options.dart`
   - Replace the placeholder in `lib/firebase_options.dart` with the generated file

6. **Add Dependencies**
   - Add these to your `pubspec.yaml`:
     ```yaml
     dependencies:
       flutter:
         sdk: flutter
       firebase_core: ^2.0.0
       firebase_auth: ^4.0.0
       firebase_database: ^10.0.0
       provider: ^6.0.0
       google_maps_flutter: ^2.0.0 # or flutter_map
       material_design_icons_flutter: ^6.0.0
     ```
   - Run `flutter pub get`

7. **Run the App**
   - `flutter run`

---

See `lib/firebase_sample_structure.txt` for a sample database structure.
