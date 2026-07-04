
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
    apiKey: 'AIzaSyBA-B-3SA5Ul7XsenvM3aFmm0aAL9b06cw',
    appId: '1:279519099922:web:9c4a785bd85d0ad33baccb',
    messagingSenderId: '279519099922',
    projectId: 'project-uas-40052',
    authDomain: 'project-uas-40052.firebaseapp.com',
    storageBucket: 'project-uas-40052.firebasestorage.app',
    measurementId: 'G-E9DRKE8ET1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDL_W7UuIA_bSL8me8WrSzOoGqlE__tWwk',
    appId: '1:279519099922:android:d6d8a0048159a5233baccb',
    messagingSenderId: '279519099922',
    projectId: 'project-uas-40052',
    storageBucket: 'project-uas-40052.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCwAZ7_CryCcTPCdLuFCiOdAFdpCYf265Y',
    appId: '1:279519099922:ios:29c4d7fc5313a5e93baccb',
    messagingSenderId: '279519099922',
    projectId: 'project-uas-40052',
    storageBucket: 'project-uas-40052.firebasestorage.app',
    iosBundleId: 'com.example.projectUts',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCwAZ7_CryCcTPCdLuFCiOdAFdpCYf265Y',
    appId: '1:279519099922:ios:29c4d7fc5313a5e93baccb',
    messagingSenderId: '279519099922',
    projectId: 'project-uas-40052',
    storageBucket: 'project-uas-40052.firebasestorage.app',
    iosBundleId: 'com.example.projectUts',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBA-B-3SA5Ul7XsenvM3aFmm0aAL9b06cw',
    appId: '1:279519099922:web:7a2ed0179c7b21e43baccb',
    messagingSenderId: '279519099922',
    projectId: 'project-uas-40052',
    authDomain: 'project-uas-40052.firebaseapp.com',
    storageBucket: 'project-uas-40052.firebasestorage.app',
    measurementId: 'G-075G6N3DF8',
  );
}
