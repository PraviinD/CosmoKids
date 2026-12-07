import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/models/auth_identity.dart';

/// External Firebase Authentication boundary. Repositories only see
/// the app's own AuthIdentity type, not Firebase SDK objects.
class FirebaseAuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _authOverride = auth;
  final FirebaseAuth? _authOverride;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  AuthIdentity? _mapUser(User? user) => user == null
      ? null : AuthIdentity(uid: user.uid, email: user.email);

  Stream<AuthIdentity?> authChanges() =>
      _auth.authStateChanges().map(_mapUser);
  AuthIdentity? get currentUser => _mapUser(_auth.currentUser);

  Future<AuthIdentity?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    return _mapUser(credential.user);
  }

  Future<AuthIdentity?> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    return _mapUser(credential.user);
  }

  Future<void> signOut() => _auth.signOut();
}
