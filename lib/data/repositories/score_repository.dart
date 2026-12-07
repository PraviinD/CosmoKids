import '../../domain/models/score.dart';
import '../services/firestore_service.dart';

class ScoreRepository {
  ScoreRepository({required this.ready, FirestoreService? service})
      : _service = service ?? FirestoreService();
  final bool ready;
  final FirestoreService _service;

  Stream<List<ScoreEntry>> top() {
    if (!ready) return Stream.value([]);
    return _service.watchLeaderboard().map((records) => [
          for (final record in records)
            ScoreEntry(
              uid: record.id,
              nickname: (record.data['nickname'] as String?) ?? 'Explorer',
              totalPoints: (record.data['totalPoints'] as num?)?.toInt() ?? 0,
            ),
        ]);
  }
}
