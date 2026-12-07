import 'package:flutter_test/flutter_test.dart';
import 'package:cosmokids/data/repositories/auth_repository.dart';
import 'package:cosmokids/data/repositories/profile_repository.dart';
import 'package:cosmokids/data/repositories/score_repository.dart';
import 'package:cosmokids/data/repositories/universe_repository.dart';
import 'package:cosmokids/data/repositories/mission_repository.dart';
import 'package:cosmokids/data/services/firebase_auth_service.dart';
import 'package:cosmokids/data/services/firestore_service.dart';
import 'package:cosmokids/data/services/mission_function_service.dart';
import 'package:cosmokids/domain/models/universe.dart';
import 'package:cosmokids/domain/models/mission.dart';

class FakeFirestore extends FirestoreService {
  final Map<String, Map<String, dynamic>> universes = {};
  String mode = 'junior';

  @override
  Future<void> createProfile(String uid, String nickname, String newMode) async {
    mode = newMode;
  }

  @override
  Stream<Map<String, dynamic>?> watchProfile(String uid) =>
      Stream.value({'nickname': 'Comet', 'mode': mode});

  @override
  Future<void> updateProfileMode(String uid, String newMode) async { mode = newMode; }

  @override
  Future<String> saveUniverse(String uid, String id, Map<String, dynamic> data) async {
    final key = id.isEmpty ? 'created-id' : id;
    universes[key] = data;
    return key;
  }

  @override
  Future<FirestoreRecord?> getUniverse(String uid, String id) async =>
      universes[id] == null ? null : FirestoreRecord(id, universes[id]!);

  @override
  Stream<List<FirestoreRecord>> watchUniverses(String uid) => Stream.value([
    for (final item in universes.entries) FirestoreRecord(item.key, item.value),
  ]);

  @override
  Future<void> deleteUniverse(String uid, String id) async { universes.remove(id); }

  @override
  Stream<List<FirestoreRecord>> watchLeaderboard({int limit = 30}) =>
      Stream.value([const FirestoreRecord('abc', {'nickname': 'Comet', 'totalPoints': 130})]);
}

class FakeMissionFunction extends MissionFunctionService {
  int calls = 0;
  @override
  Future<Map<String, dynamic>> submitMission({
    required String missionId, required String mode,
    required String questionId, required List<String> answer,
  }) async {
    calls++;
    return {'correct': true, 'earned': calls == 1 ? 50 : 0,
      'alreadyCompleted': calls > 1};
  }
}

void main() {
  test('repositories use injected Firestore service for profile and universe data', () async {
    final firestore = FakeFirestore();
    final profile = ProfileRepository(ready: true, service: firestore);
    await profile.create('abc', 'Comet', 'junior');
    expect((await profile.watch('abc').first)?.nickname, 'Comet');
    await profile.setMode('abc', 'explorer');
    expect((await profile.watch('abc').first)?.mode, 'explorer');
    await expectLater(profile.create('abc', '!', 'junior'), throwsArgumentError);

    final repo = UniverseRepository(ready: true, service: firestore);
    const planet = CustomPlanet(id: 'p1', name: 'Blue', colorValue: 0xff22d3ee,
      size: 1, orbitRadius: .4, orbitSpeed: .7);
    final saved = Universe(id: '', title: 'Five Planet Test', planets: [planet]);
    final id = await repo.save('abc', saved);
    expect(id, 'created-id');
    final loaded = await repo.get('abc', id);
    expect(loaded?.title, 'Five Planet Test');
    expect((await repo.watchAll('abc').first).length, 1);
    await repo.delete('abc', id);
    expect(await repo.get('abc', id), isNull);

    final top = ScoreRepository(ready: true, service: firestore);
    expect((await top.top().first).single.totalPoints, 130);
  });

  test('offline authentication does not attempt SDK access', () async {
    final repo = AuthRepository(ready: false, service: FirebaseAuthService());
    expect(await repo.authChanges().first, isNull);
    expect(repo.currentUser, isNull);
    await repo.signOut();
    await expectLater(repo.signIn('a@b.com', 'password'), throwsStateError);
  });

  test('mission repository trusts server response and does not award points locally', () async {
    final fake = FakeMissionFunction();
    final repo = MissionRepository(ready: true, service: fake);
    final first = await repo.submit(MissionKind.order, 'junior', 'q1', ['Mercury']);
    final repeated = await repo.submit(MissionKind.order, 'junior', 'q1', ['Mercury']);
    expect(first.earned, 50);
    expect(repeated.earned, 0);
    expect(repeated.alreadyCompleted, isTrue);
    expect(fake.calls, 2);
  });
}
