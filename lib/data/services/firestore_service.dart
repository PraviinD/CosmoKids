import 'package:cloud_firestore/cloud_firestore.dart';

/// Raw Firestore record. Repository classes convert these to domain objects.
class FirestoreRecord {
  const FirestoreRecord(this.id, this.data);
  final String id;
  final Map<String, dynamic> data;
}

/// Firestore is the single external data source shared by the profile,
/// universe and leaderboard repositories. No Firebase SDK calls are needed
/// in those repositories or in UI code.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _firestoreOverride = firestore;
  final FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _universes(String uid) =>
      _db.collection('users').doc(uid).collection('universes');

  Future<void> createProfile(String uid, String nickname, String mode) =>
      _db.collection('users').doc(uid).set({
        'nickname': nickname,
        'mode': mode,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Stream<Map<String, dynamic>?> watchProfile(String uid) =>
      _db.collection('users').doc(uid).snapshots().map((doc) => doc.data());

  Future<void> updateProfileMode(String uid, String mode) =>
      _db.collection('users').doc(uid).update({'mode': mode});

  Stream<List<FirestoreRecord>> watchUniverses(String uid) => _universes(uid)
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snap) => [
            for (final doc in snap.docs) FirestoreRecord(doc.id, doc.data()),
          ]);

  Future<FirestoreRecord?> getUniverse(String uid, String id) async {
    final doc = await _universes(uid).doc(id).get();
    final data = doc.data();
    return data == null ? null : FirestoreRecord(doc.id, data);
  }

  Future<String> saveUniverse(
      String uid, String universeId, Map<String, dynamic> data) async {
    final collection = _universes(uid);
    final doc = universeId.isEmpty ? collection.doc() : collection.doc(universeId);
    await doc.set({...data, 'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true));
    return doc.id;
  }

  Future<void> deleteUniverse(String uid, String id) =>
      _universes(uid).doc(id).delete();

  Stream<List<FirestoreRecord>> watchLeaderboard({int limit = 30}) => _db
      .collection('leaderboard')
      .orderBy('totalPoints', descending: true)
      .limit(limit)
      .snapshots()
      .map((snap) => [
            for (final doc in snap.docs) FirestoreRecord(doc.id, doc.data()),
          ]);
}
