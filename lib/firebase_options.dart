// Opciones públicas de identificación generadas por FlutterFire para Android.
// La autorización de los datos se aplica mediante Firebase Auth y firestore.rules.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

/// Configuración de Firebase por plataforma.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Wallet UNSAAC se distribuye solo para Android. '
      'Plataforma detectada: $defaultTargetPlatform.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAggQ4b10_drJXe0JTZrp-tJ9_qHdZ6fRU',
    appId: '1:219271922121:android:eab7abf3485aa4a669a818',
    messagingSenderId: '219271922121',
    projectId: 'wallet-unsaac-bb1b5',
    storageBucket: 'wallet-unsaac-bb1b5.firebasestorage.app',
  );
}
