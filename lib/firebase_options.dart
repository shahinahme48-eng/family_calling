import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCTEKkjNY8QjaGp9nfFe_vdf8ZtiSElaLo',
    appId: '1:718765159352:web:6f5d8c9b2e1a4f7d',
    messagingSenderId: '718765159352',
    projectId: 'earnest-math-480508-i1',
    authDomain: 'earnest-math-480508-i1.firebaseapp.com',
    databaseURL: 'https://earnest-math-480508-i1-default-rtdb.firebaseio.com',
    storageBucket: 'earnest-math-480508-i1.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCTEKkjNY8QjaGp9nfFe_vdf8ZtiSElaLo',
    appId: '1:718765159352:android:1a2b3c4d5e6f7g8h',
    messagingSenderId: '718765159352',
    projectId: 'earnest-math-480508-i1',
    databaseURL: 'https://earnest-math-480508-i1-default-rtdb.firebaseio.com',
    storageBucket: 'earnest-math-480508-i1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCTEKkjNY8QjaGp9nfFe_vdf8ZtiSElaLo',
    appId: '1:718765159352:ios:1a2b3c4d5e6f7g8h',
    messagingSenderId: '718765159352',
    projectId: 'earnest-math-480508-i1',
    databaseURL: 'https://earnest-math-480508-i1-default-rtdb.firebaseio.com',
    storageBucket: 'earnest-math-480508-i1.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCTEKkjNY8QjaGp9nfFe_vdf8ZtiSElaLo',
    appId: '1:718765159352:macos:1a2b3c4d5e6f7g8h',
    messagingSenderId: '718765159352',
    projectId: 'earnest-math-480508-i1',
    databaseURL: 'https://earnest-math-480508-i1-default-rtdb.firebaseio.com',
    storageBucket: 'earnest-math-480508-i1.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCTEKkjNY8QjaGp9nfFe_vdf8ZtiSElaLo',
    appId: '1:718765159352:windows:1a2b3c4d5e6f7g8h',
    messagingSenderId: '718765159352',
    projectId: 'earnest-math-480508-i1',
    databaseURL: 'https://earnest-math-480508-i1-default-rtdb.firebaseio.com',
    storageBucket: 'earnest-math-480508-i1.firebasestorage.app',
  );
}
