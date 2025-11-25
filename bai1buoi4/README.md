
# Personal Expense App (Flutter) - Scaffold

This is a ready-to-run Flutter project scaffold for a Personal Expense Manager app with:
- Firebase Authentication (email/password)
- Per-user Firestore collection for transactions
- Transaction input form with validation
- StreamBuilder-based real-time transaction list
- Simple CustomPainter chart (pie + line starter)
- Sliver-based scrolling for performance

**Important:** You must configure Firebase for Android & iOS and add platform files (google-services.json / GoogleService-Info.plist). See setup steps below.

## Setup (short)
1. Install Flutter SDK and ensure `flutter` is on PATH.
2. Create a Firebase project and enable Email/Password in Authentication and create a Firestore DB.
3. Add Firebase Android & iOS apps and download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS).
4. Place them into `android/app/` and `ios/Runner/` respectively.
5. Run `flutter pub get` in the project folder.
6. Run `flutter run` (or use an emulator / physical device).

## Notes
- This scaffold includes the main code to handle auth, Firestore transactions, UI and charts.
- You will still need to supply platform Firebase config files. For web support, follow Firebase web steps and update `index.html` accordingly.
- The chart code is a starter — you can replace with packages like `fl_chart` if desired.
