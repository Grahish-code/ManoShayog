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
    apiKey: 'AIzaSyCLwdBuglDZeJBvpuImiksBnHnADGZtmp0',
    appId: '1:401002859368:web:f3ecb96c1523ef3b0b64dd',
    messagingSenderId: '401002859368',
    projectId: 'automessage-a7241',
    authDomain: 'automessage-a7241.firebaseapp.com',
    storageBucket: 'automessage-a7241.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA7bp06teiz-UwP2xGUa0_bZDjo48pOUtc',
    appId: '1:401002859368:android:74dfe38cfd40a9f80b64dd',
    messagingSenderId: '401002859368',
    projectId: 'automessage-a7241',
    storageBucket: 'automessage-a7241.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBYBflmIzIcHZ0mPUFdONBX59Sop8ktS6E',
    appId: '1:401002859368:ios:4f8a5ef6560920800b64dd',
    messagingSenderId: '401002859368',
    projectId: 'automessage-a7241',
    storageBucket: 'automessage-a7241.firebasestorage.app',
    iosBundleId: 'com.example.manosahoyogFlutter',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBYBflmIzIcHZ0mPUFdONBX59Sop8ktS6E',
    appId: '1:401002859368:ios:4f8a5ef6560920800b64dd',
    messagingSenderId: '401002859368',
    projectId: 'automessage-a7241',
    storageBucket: 'automessage-a7241.firebasestorage.app',
    iosBundleId: 'com.example.manosahoyogFlutter',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCLwdBuglDZeJBvpuImiksBnHnADGZtmp0',
    appId: '1:401002859368:web:24b999d11bb700c20b64dd',
    messagingSenderId: '401002859368',
    projectId: 'automessage-a7241',
    authDomain: 'automessage-a7241.firebaseapp.com',
    storageBucket: 'automessage-a7241.firebasestorage.app',
  );
}
