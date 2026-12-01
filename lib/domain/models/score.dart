class ScoreEntry {
  const ScoreEntry({required this.uid,required this.nickname,required this.totalPoints});
  final String uid;
  final String nickname;
  final int totalPoints;
}
class MissionResult {
  const MissionResult({required this.correct,required this.earned,required this.alreadyCompleted});
  final bool correct;
  final int earned;
  final bool alreadyCompleted;
}
