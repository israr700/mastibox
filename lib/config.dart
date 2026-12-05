import 'package:firebase_core/firebase_core.dart';

/// Firebase project "memzy-5b3b3" – user app (com.israr.memzy).
/// These keys are not secret: the Firestore rules decide who can read/write.
const kFirebase = FirebaseOptions(
  apiKey: 'AIzaSyDPcJ_s3eI3Tkv8OhhlnjsSzInn9KI-IL4',
  appId: '1:650546011860:android:82d85a75a2d45bde69a541',
  messagingSenderId: '650546011860',
  projectId: 'memzy-5b3b3',
  storageBucket: 'memzy-5b3b3.firebasestorage.app',
);

const kCloudName = 'deao9zkq3';

/// Phone numbers are turned into a private login id (no SMS needed).
const kPhoneDomain = 'phone.memzy.app';
