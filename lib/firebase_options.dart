import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBnJS0bIxBX2Wyc3B6Q-lgajhAFrXFyVFk',
    appId: '1:509064704082:android:de1b2869dfcd22d5242f8b',
    messagingSenderId: '509064704082',
    projectId: 'vijay-school-homework-app',
    storageBucket: 'vijay-school-homework-app.appspot.com',
  );
}
