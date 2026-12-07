import '../../domain/models/auth_identity.dart';
import '../services/firebase_auth_service.dart';

class AuthRepository {
  AuthRepository({required this.ready, FirebaseAuthService? service})
      : _service = service ?? FirebaseAuthService();

  final bool ready;
  final FirebaseAuthService _service;

  Stream<AuthIdentity?> authChanges() => ready
      ? _service.authChanges()
      : Stream<AuthIdentity?>.value(null);
  AuthIdentity? get currentUser => ready ? _service.currentUser : null;

  Future<AuthIdentity?> signIn(String email, String password) async {
    if (!ready) throw StateError('Connect Firebase before signing in.');
    return _service.signIn(email.trim(), password);
  }

  Future<AuthIdentity?> signUp(String email, String password) async {
    if (!ready) throw StateError('Connect Firebase before creating an account.');
    return _service.signUp(email.trim(), password);
  }

  Future<void> signOut() async {
    if (ready) await _service.signOut();
  }
}
