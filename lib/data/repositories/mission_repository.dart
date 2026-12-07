import '../../domain/models/mission.dart';
import '../../domain/models/score.dart';
import '../services/mission_function_service.dart';

class MissionRepository {
  MissionRepository({required this.ready, MissionFunctionService? service})
      : _service = service ?? MissionFunctionService();

  final bool ready;
  final MissionFunctionService _service;

  // The server independently checks answers and awards each mission once.
  Future<MissionResult> submit(
      MissionKind kind, String mode, String questionId, List<String> answer) async {
    if (!ready) throw StateError('Connect Firebase to earn ranked points.');
    final data = await _service.submitMission(
      missionId: kind.name,
      mode: mode,
      questionId: questionId,
      answer: answer,
    );
    return MissionResult(
      correct: data['correct'] == true,
      earned: (data['earned'] as num?)?.toInt() ?? 0,
      alreadyCompleted: data['alreadyCompleted'] == true,
    );
  }
}
