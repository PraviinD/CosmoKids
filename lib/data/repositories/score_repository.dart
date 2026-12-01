import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/score.dart';
class ScoreRepository {
  ScoreRepository({required this.ready});
  final bool ready;
  Stream<List<ScoreEntry>> top() {
    if (!ready) return Stream.value([]);
    return FirebaseFirestore.instance.collection('leaderboard')
      .orderBy('totalPoints',descending:true).limit(30).snapshots().map((snapshot) =>
      snapshot.docs.map((doc) => ScoreEntry(uid:doc.id,
        nickname:(doc.data()['nickname'] as String?) ?? 'Explorer',
        totalPoints:(doc.data()['totalPoints'] as num?)?.toInt() ?? 0)).toList());
  }
}
