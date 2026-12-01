// Placeholder intentionally included so offline/visitor mode can compile.
// Run `flutterfire configure` in this folder to REPLACE this file with your
// project's real FirebaseOptions. Do not put API credentials in chat.
import 'package:firebase_core/firebase_core.dart';
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw StateError('Run flutterfire configure before using online features.');
}
