import '../../domain/models/universe.dart';
import '../services/firestore_service.dart';

class UniverseRepository {
  UniverseRepository({required this.ready, FirestoreService? service})
      : _service = service ?? FirestoreService();
  final bool ready;
  final FirestoreService _service;

  Stream<List<Universe>> watchAll(String uid) {
    if (!ready) return Stream.value([]);
    return _service.watchUniverses(uid).map((records) => [
          for (final record in records) Universe.fromMap(record.id, record.data),
        ]);
  }

  Future<Universe?> get(String uid, String id) async {
    if (!ready) throw StateError('Cloud is unavailable.');
    final record = await _service.getUniverse(uid, id);
    return record == null ? null : Universe.fromMap(record.id, record.data);
  }

  Future<String> save(String uid, Universe universe) async {
    final validation = validateUniverse(universe);
    if (validation != null) throw ArgumentError(validation);
    if (!ready) throw StateError('Cloud is unavailable.');
    return _service.saveUniverse(uid, universe.id, universe.toMap());
  }

  Future<void> delete(String uid, String universeId) async {
    if (!ready) throw StateError('Cloud is unavailable.');
    await _service.deleteUniverse(uid, universeId);
  }
}
