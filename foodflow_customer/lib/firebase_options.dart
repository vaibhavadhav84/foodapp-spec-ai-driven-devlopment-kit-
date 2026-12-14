// File generated for Firebase configuration.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBGcPG6LSmOGGIbkKBln6_sX4ONGN-yYYY',
    appId: '1:789345158481:android:220b26965e0a0af4af7f70',
    messagingSenderId: '789345158481',
    projectId: 'foodflow-customer',
    storageBucket: 'foodflow-customer.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBGcPG6LSmOGGIbkKBln6_sX4ONGN-yYYY',
    appId: '1:789345158481:android:220b26965e0a0af4af7f70',
    messagingSenderId: '789345158481',
    projectId: 'foodflow-customer',
    storageBucket: 'foodflow-customer.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBGcPG6LSmOGGIbkKBln6_sX4ONGN-yYYY',
    appId: '1:789345158481:android:220b26965e0a0af4af7f70',
    messagingSenderId: '789345158481',
    projectId: 'foodflow-customer',
    storageBucket: 'foodflow-customer.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBGcPG6LSmOGGIbkKBln6_sX4ONGN-yYYY',
    appId: '1:789345158481:android:220b26965e0a0af4af7f70',
    messagingSenderId: '789345158481',
    projectId: 'foodflow-customer',
    storageBucket: 'foodflow-customer.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBGcPG6LSmOGGIbkKBln6_sX4ONGN-yYYY',
    appId: '1:789345158481:android:220b26965e0a0af4af7f70',
    messagingSenderId: '789345158481',
    projectId: 'foodflow-customer',
    storageBucket: 'foodflow-customer.firebasestorage.app',
  );
}
