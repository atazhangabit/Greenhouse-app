// TEMPLATE. Do NOT put real keys here and do NOT commit lib/firebase_options.dart.
// Create the real file with:  flutterfire configure
// (or copy this file to lib/firebase_options.dart and paste your values locally).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions currentPlatform = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );
}
