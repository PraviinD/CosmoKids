/// Mission questions are bundled for offline play.
/// The Firebase Function has an independent trusted answer key keyed by id.
enum MissionKind { order, match, orbit }

class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.prompt,
    required this.kind,
    required this.answers,
    required this.correct,
    required this.points,
  });

  final String id;
  final String title;
  final String prompt;
  final MissionKind kind;
  final List<String> answers;
  final List<String> correct;
  final int points;
}

/// Each mission/level can contain several questions. Points are still earned
/// only once per mission/level, irrespective of the question presented.
List<Mission> missionBank(MissionKind kind, String mode) {
  final explorer = mode == 'explorer';
  switch (kind) {
    case MissionKind.order:
      return [
        Mission(
          id: explorer ? 'order-e1' : 'order-j1',
          title: 'Order from the Sun',
          prompt: explorer
              ? 'Arrange all eight planets, closest to farthest from the Sun.'
              : 'Arrange these four planets, closest to farthest from the Sun.',
          kind: kind,
          answers: explorer
              ? ['Earth', 'Neptune', 'Mercury', 'Jupiter', 'Mars', 'Uranus', 'Venus', 'Saturn']
              : ['Mars', 'Mercury', 'Earth', 'Venus'],
          correct: explorer
              ? ['Mercury', 'Venus', 'Earth', 'Mars', 'Jupiter', 'Saturn', 'Uranus', 'Neptune']
              : ['Mercury', 'Venus', 'Earth', 'Mars'],
          points: explorer ? 80 : 50,
        ),
      ];
    case MissionKind.match:
      if (explorer) {
        return const [
          Mission(id: 'match-e1', title: 'Planet Detective',
            prompt: 'Which planet is orbited by the moon Ganymede?',
            kind: MissionKind.match,
            answers: ['Jupiter', 'Saturn', 'Uranus', 'Neptune'], correct: ['Jupiter'], points: 80),
          Mission(id: 'match-e2', title: 'Planet Detective',
            prompt: 'Titan, the moon with a thick atmosphere, orbits which planet?',
            kind: MissionKind.match,
            answers: ['Neptune', 'Saturn', 'Jupiter', 'Uranus'], correct: ['Saturn'], points: 80),
          Mission(id: 'match-e3', title: 'Planet Detective',
            prompt: 'Which planet has the Great Red Spot, a long-lived storm?',
            kind: MissionKind.match,
            answers: ['Saturn', 'Jupiter', 'Mars', 'Neptune'], correct: ['Jupiter'], points: 80),
          Mission(id: 'match-e4', title: 'Planet Detective',
            prompt: 'Which planet has the hottest average surface temperature?',
            kind: MissionKind.match,
            answers: ['Mercury', 'Venus', 'Earth', 'Mars'], correct: ['Venus'], points: 80),
          Mission(id: 'match-e5', title: 'Planet Detective',
            prompt: 'Which planet has a moon named Triton?',
            kind: MissionKind.match,
            answers: ['Jupiter', 'Uranus', 'Saturn', 'Neptune'], correct: ['Neptune'], points: 80),
        ];
      }
      return const [
        Mission(id: 'match-j1', title: 'Planet Detective',
          prompt: 'Which planet has the bright, wide rings made mainly of ice?',
          kind: MissionKind.match,
          answers: ['Mars', 'Saturn', 'Venus', 'Earth'], correct: ['Saturn'], points: 50),
        Mission(id: 'match-j2', title: 'Planet Detective',
          prompt: 'Which planet is known as the Red Planet?',
          kind: MissionKind.match,
          answers: ['Mercury', 'Mars', 'Jupiter', 'Earth'], correct: ['Mars'], points: 50),
        Mission(id: 'match-j3', title: 'Planet Detective',
          prompt: 'Which planet is our home, with oceans and life?',
          kind: MissionKind.match,
          answers: ['Neptune', 'Venus', 'Earth', 'Uranus'], correct: ['Earth'], points: 50),
        Mission(id: 'match-j4', title: 'Planet Detective',
          prompt: 'Which planet is the largest in our Solar System?',
          kind: MissionKind.match,
          answers: ['Saturn', 'Jupiter', 'Neptune', 'Earth'], correct: ['Jupiter'], points: 50),
        Mission(id: 'match-j5', title: 'Planet Detective',
          prompt: 'Which planet is closest to the Sun?',
          kind: MissionKind.match,
          answers: ['Mercury', 'Venus', 'Earth', 'Mars'], correct: ['Mercury'], points: 50),
      ];
    case MissionKind.orbit:
      if (explorer) {
        return const [
          Mission(id: 'orbit-e1', title: 'Launch a Spacecraft',
            prompt: 'Which planet spins almost on its side?',
            kind: MissionKind.orbit,
            answers: ['Uranus', 'Neptune', 'Jupiter', 'Earth'], correct: ['Uranus'], points: 80),
          Mission(id: 'orbit-e2', title: 'Launch a Spacecraft',
            prompt: 'Which planet takes the longest time to orbit the Sun?',
            kind: MissionKind.orbit,
            answers: ['Saturn', 'Uranus', 'Neptune', 'Jupiter'], correct: ['Neptune'], points: 80),
          Mission(id: 'orbit-e3', title: 'Launch a Spacecraft',
            prompt: 'Which planet completes an orbit of the Sun in about 88 Earth days?',
            kind: MissionKind.orbit,
            answers: ['Venus', 'Mars', 'Mercury', 'Earth'], correct: ['Mercury'], points: 80),
          Mission(id: 'orbit-e4', title: 'Launch a Spacecraft',
            prompt: 'Which planet takes about 687 Earth days to orbit the Sun?',
            kind: MissionKind.orbit,
            answers: ['Venus', 'Mars', 'Earth', 'Jupiter'], correct: ['Mars'], points: 80),
          Mission(id: 'orbit-e5', title: 'Launch a Spacecraft',
            prompt: 'Which planet orbits between Saturn and Neptune?',
            kind: MissionKind.orbit,
            answers: ['Jupiter', 'Earth', 'Uranus', 'Mars'], correct: ['Uranus'], points: 80),
        ];
      }
      return const [
        Mission(id: 'orbit-j1', title: 'Launch a Spacecraft',
          prompt: 'Choose the fourth planet from the Sun.',
          kind: MissionKind.orbit,
          answers: ['Earth', 'Venus', 'Mars', 'Mercury'], correct: ['Mars'], points: 50),
        Mission(id: 'orbit-j2', title: 'Launch a Spacecraft',
          prompt: 'Choose the second planet from the Sun.',
          kind: MissionKind.orbit,
          answers: ['Mercury', 'Earth', 'Venus', 'Mars'], correct: ['Venus'], points: 50),
        Mission(id: 'orbit-j3', title: 'Launch a Spacecraft',
          prompt: 'Choose the eighth planet from the Sun.',
          kind: MissionKind.orbit,
          answers: ['Jupiter', 'Uranus', 'Saturn', 'Neptune'], correct: ['Neptune'], points: 50),
        Mission(id: 'orbit-j4', title: 'Launch a Spacecraft',
          prompt: 'Choose the third planet from the Sun.',
          kind: MissionKind.orbit,
          answers: ['Venus', 'Earth', 'Mercury', 'Mars'], correct: ['Earth'], points: 50),
        Mission(id: 'orbit-j5', title: 'Launch a Spacecraft',
          prompt: 'Choose the seventh planet from the Sun.',
          kind: MissionKind.orbit,
          answers: ['Neptune', 'Uranus', 'Saturn', 'Jupiter'], correct: ['Uranus'], points: 50),
      ];
  }
}

/// Backward-compatible helper for existing unit tests.
Mission missionFor(MissionKind kind, String mode) => missionBank(kind, mode).first;

bool checkMission(Mission mission, List<String> answer) {
  if (answer.length != mission.correct.length) return false;
  for (var i = 0; i < answer.length; i++) {
    if (answer[i] != mission.correct[i]) return false;
  }
  return true;
}
