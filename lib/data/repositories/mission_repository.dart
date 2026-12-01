import 'package:cloud_functions/cloud_functions.dart';
import '../../domain/models/mission.dart';
import '../../domain/models/score.dart';

class MissionRepository {
  MissionRepository({required this.ready});
  final bool ready;
  // The server independently checks the answer, awards each mission only once,
  // and writes totals via Admin SDK. The client never sets its own points.
  Future<MissionResult> submit(MissionKind kind,String mode,String questionId,List<String> answer) async {
    if (!ready) throw StateError('Connect Firebase to earn ranked points.');
    final result = await FirebaseFunctions.instanceFor(region:'us-central1')
      .httpsCallable('submitMission').call<Map<String,dynamic>>({
        'missionId':kind.name,'mode':mode,'questionId':questionId,'answer':answer,
      });
    final data=result.data;
    return MissionResult(correct:data['correct']==true,
      earned:(data['earned'] as num?)?.toInt() ?? 0,
      alreadyCompleted:data['alreadyCompleted']==true);
  }
}
