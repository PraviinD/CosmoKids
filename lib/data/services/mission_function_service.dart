import 'package:cloud_functions/cloud_functions.dart';

/// All calls to the trusted Cloud Function pass through this service.
/// Only the backend verifies answers and awards leaderboard points.
class MissionFunctionService {
  MissionFunctionService({FirebaseFunctions? functions}) : _functionsOverride = functions;
  final FirebaseFunctions? _functionsOverride;
  FirebaseFunctions get _functions =>
      _functionsOverride ?? FirebaseFunctions.instanceFor(region: 'us-central1');

  Future<Map<String, dynamic>> submitMission({
    required String missionId,
    required String mode,
    required String questionId,
    required List<String> answer,
  }) async {
    final result = await _functions.httpsCallable('submitMission').call<Map<String, dynamic>>({
      'missionId': missionId,
      'mode': mode,
      'questionId': questionId,
      'answer': answer,
    });
    return result.data;
  }
}
