import '../services/firestore_service.dart';

class CosmoProfile {
  const CosmoProfile({required this.nickname, required this.mode});
  final String nickname;
  final String mode;
}

class ProfileRepository {
  ProfileRepository({required this.ready, FirestoreService? service})
      : _service = service ?? FirestoreService();

  final bool ready;
  final FirestoreService _service;

  Future<void> create(String uid, String nickname, String mode) async {
    if (!ready) throw StateError('Firebase is not configured.');
    final clean = nickname.trim();
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9 _-]{0,18}[A-Za-z0-9]$').hasMatch(clean)) {
      throw ArgumentError('Nickname must be 2–20 letters, numbers, spaces, _ or -.');
    }
    if (!['junior', 'explorer'].contains(mode)) {
      throw ArgumentError('Invalid learning mode');
    }
    await _service.createProfile(uid, clean, mode);
  }

  Stream<CosmoProfile?> watch(String uid) {
    if (!ready) return Stream<CosmoProfile?>.value(null);
    return _service.watchProfile(uid).map((data) => data == null
        ? null
        : CosmoProfile(
            nickname: (data['nickname'] as String?) ?? 'Space Explorer',
            mode: (data['mode'] as String?) ?? 'junior',
          ));
  }

  Future<void> setMode(String uid, String mode) async {
    if (!ready) return;
    if (!['junior', 'explorer'].contains(mode)) {
      throw ArgumentError('Invalid learning mode');
    }
    await _service.updateProfileMode(uid, mode);
  }
}
