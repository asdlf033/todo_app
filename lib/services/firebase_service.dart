import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static Future<void> initialize() async {
    await Firebase.initializeApp();
    _isInitialized = true;
    if (kDebugMode) {
      debugPrint('Firebase 초기화 성공');
    }
  }
}
