import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  AuthRepository({required this.ready});
  final bool ready;
  Stream<User?> authChanges() => ready
      ? FirebaseAuth.instance.authStateChanges() : Stream<User?>.value(null);
  User? get currentUser => ready ? FirebaseAuth.instance.currentUser : null;

  Future<UserCredential> signIn(String email, String password) async {
    if (!ready) throw StateError('Connect Firebase before signing in.');
    return FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(),password:password);
  }
  Future<UserCredential> signUp(String email, String password) async {
    if (!ready) throw StateError('Connect Firebase before creating an account.');
    return FirebaseAuth.instance.createUserWithEmailAndPassword(email:email.trim(),password:password);
  }
  Future<void> signOut() async {
    if (ready) await FirebaseAuth.instance.signOut();
  }
}
