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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyBHuhvEqvmNc-0qcHt-VU0hThdUn9JaC8I',
    appId: '1:1055898307569:web:6245b0d38b9d2e1f835250',
    messagingSenderId: '1055898307569',
    projectId: 'my-ecommerce-app-2004',
    authDomain: 'my-ecommerce-app-2004.firebaseapp.com',
    storageBucket: 'my-ecommerce-app-2004.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBpYZIL0ygl7FzgN9CKM2he2IMTuZuz-Ek',
    appId: '1:1055898307569:android:0027d45a36378bfd835250',
    messagingSenderId: '1055898307569',
    projectId: 'my-ecommerce-app-2004',
    storageBucket: 'my-ecommerce-app-2004.firebasestorage.app',
  );
}
