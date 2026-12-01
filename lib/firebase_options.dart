import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Configuração Android obtida de android/app/google-services.json.
/// Para adicionar outras plataformas, execute `flutterfire configure`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'Firebase configurado apenas para Android. Execute flutterfire configure para adicionar esta plataforma.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyALTCQMfg3icMwKvQyO2i5y-wr8XN7Zh-M',
    appId: '1:925303157902:android:5b84f3f5554474535605df',
    messagingSenderId: '925303157902',
    projectId: 'gestao-academica-3b26d',
    storageBucket: 'gestao-academica-3b26d.firebasestorage.app',
  );
}
