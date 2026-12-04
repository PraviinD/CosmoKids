import '../../domain/models/mission.dart';

/// Repository providing the bundled, offline interactive mission catalogue.
/// The server has its own separate answer key for ranked submissions.
class MissionCatalogRepository {
  const MissionCatalogRepository();
  List<Mission> questionsFor(MissionKind kind,String mode)=>missionBank(kind,mode);
  bool isCorrect(Mission mission,List<String> answer)=>checkMission(mission,answer);
}
