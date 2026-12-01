import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/universe.dart';

class UniverseRepository {
  UniverseRepository({required this.ready});
  final bool ready;
  CollectionReference<Map<String,dynamic>> _col(String uid) =>
    FirebaseFirestore.instance.collection('users').doc(uid).collection('universes');
  Stream<List<Universe>> watchAll(String uid) {
    if (!ready) return Stream.value([]);
    return _col(uid).orderBy('updatedAt',descending:true).snapshots().map((snapshot) =>
      snapshot.docs.map((doc) => Universe.fromMap(doc.id,doc.data())).toList());
  }
  Future<Universe?> get(String uid,String id) async {
    if (!ready) throw StateError('Cloud is unavailable.');
    final doc=await _col(uid).doc(id).get();
    return doc.exists ? Universe.fromMap(doc.id,doc.data()!) : null;
  }
  Future<String> save(String uid,Universe universe) async {
    final validation=validateUniverse(universe);
    if (validation!=null) throw ArgumentError(validation);
    if (!ready) throw StateError('Cloud is unavailable.');
    final doc=universe.id.isEmpty ? _col(uid).doc() : _col(uid).doc(universe.id);
    await doc.set({...universe.toMap(), 'updatedAt':FieldValue.serverTimestamp()},
      SetOptions(merge:true));
    return doc.id;
  }
  Future<void> delete(String uid,String universeId) async {
    if (!ready) throw StateError('Cloud is unavailable.');
    await _col(uid).doc(universeId).delete();
  }
}
