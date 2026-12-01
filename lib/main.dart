import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'data/repositories/providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    firebaseReady = true;
  } catch (e) {
    // A visitor can still explore the bundled astronomy content without cloud setup.
    debugPrint('Firebase not configured: $e');
  }
  runApp(ProviderScope(overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)],
    child: const CosmoKidsApp()));
}
