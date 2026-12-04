import 'package:cloud_firestore/cloud_firestore.dart';

class CosmoProfile {
  const CosmoProfile({required this.nickname,required this.mode});
  final String nickname;
  final String mode;
}
class ProfileRepository {
  ProfileRepository({required this.ready});
  final bool ready;
  CollectionReference<Map<String,dynamic>> get _users => FirebaseFirestore.instance.collection('users');

  Future<void> create(String uid,String nickname,String mode) async {
    if (!ready) throw StateError('Firebase is not configured.');
    final clean = nickname.trim();
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9 _-]{0,18}[A-Za-z0-9]$').hasMatch(clean)) {
      throw ArgumentError('Nickname must be 2–20 letters, numbers, spaces, _ or -.');
    }
    await _users.doc(uid).set({'nickname':clean,'mode':mode,
      'createdAt':FieldValue.serverTimestamp()});
  }
  Stream<CosmoProfile?> watch(String uid) {
    if (!ready) return Stream<CosmoProfile?>.value(null);
    return _users.doc(uid).snapshots().map((doc) => doc.exists
      ? CosmoProfile(nickname:(doc.data()?['nickname'] as String?) ?? 'Space Explorer',
          mode:(doc.data()?['mode'] as String?) ?? 'junior') : null);
  }
  Future<void> setMode(String uid,String mode) async {
    if (!ready) return;
    if (!['junior','explorer'].contains(mode)) throw ArgumentError('Invalid learning mode');
    await _users.doc(uid).update({'mode':mode});
  }
}
