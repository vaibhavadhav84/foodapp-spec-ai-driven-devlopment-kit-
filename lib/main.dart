import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/food_flow_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // TODO: Add your Firebase options here.
  // Run `flutterfire configure` in this directory to auto-generate firebase_options.dart
  // Then replace the line below:
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  //
  // For development without Firebase configured yet, Firebase.initializeApp() 
  // will throw if no google-services.json / GoogleService-Info.plist is present.
  // Steps to connect Firebase:
  // 1. Create a Firebase project at https://console.firebase.google.com
  // 2. Install FlutterFire CLI: dart pub global activate flutterfire_cli
  // 3. Run: flutterfire configure --project=YOUR_PROJECT_ID
  // 4. Remove the try/catch below and uncomment the proper initialization.

  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase not yet configured — run `flutterfire configure` to set up.
    debugPrint('⚠️ Firebase not configured: $e');
    debugPrint('👉 Run: flutterfire configure --project=your-project-id');
  }

  runApp(const FoodFlowApp());
}
