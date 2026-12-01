import 'package:flutter_test/flutter_test.dart';
import 'package:cosmokids/domain/models/mission.dart';

void main(){
  test('junior mission accepts correct ordering',(){
    final m=missionFor(MissionKind.order,'junior');
    expect(checkMission(m,['Mercury','Venus','Earth','Mars']),isTrue);
  });
  test('wrong order never scores',(){
    final m=missionFor(MissionKind.order,'junior');
    expect(checkMission(m,['Mercury','Earth','Venus','Mars']),isFalse);
  });
  test('advanced mission has different answer and value',(){
    final m=missionFor(MissionKind.match,'explorer');
    expect(m.correct,['Jupiter']);
    expect(m.points,80);
  });
  test('five match questions are available for both levels', () {
    expect(missionBank(MissionKind.match, 'junior').length, 5);
    expect(missionBank(MissionKind.match, 'explorer').length, 5);
    expect(missionBank(MissionKind.orbit, 'junior').length, 5);
    expect(missionBank(MissionKind.orbit, 'explorer').length, 5);
  });
  test('all question variations have unique IDs and a valid answer', () {
    final ids = <String>{};
    for (final mode in ['junior', 'explorer']) {
      for (final kind in MissionKind.values) {
        for (final mission in missionBank(kind, mode)) {
          expect(ids.add(mission.id), isTrue);
          expect(mission.answers.toSet().length, mission.answers.length);
          expect(checkMission(mission, mission.correct), isTrue);
          expect(mission.answers.toSet().containsAll(mission.correct), isTrue);
        }
      }
    }
  });
}

// Additional test group for the rotating local question bank.
// Existing tests above remain unchanged.
