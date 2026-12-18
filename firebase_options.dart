import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// OPTIONAL. Leave the placeholders as they are and UBite runs in "local mode"
/// (data is stored in the browser, nothing else to set up).
///
/// To use real Firebase, paste your web app config from
/// Firebase Console > Project settings > Your apps > Web app, and make sure
/// Email/Password sign-in and Firestore are enabled. UBite switches to
/// Firebase automatically as soon as apiKey is not the placeholder.
class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static bool get isConfigured =>
      currentPlatform.apiKey.isNotEmpty &&
      !currentPlatform.apiKey.startsWith('YOUR_');
}
