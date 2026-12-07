/// Minimal signed-in user data needed by the app. Firebase SDK types stay in
/// the Authentication service, not the repositories or ViewModels.
class AuthIdentity {
  const AuthIdentity({required this.uid, this.email});
  final String uid;
  final String? email;
}
