import '../../domain/models/auth_identity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/universe.dart';
import '../../domain/models/score.dart';
import '../services/planet_catalog_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../services/mission_function_service.dart';
import 'space_discovery_repository.dart';
import 'auth_repository.dart';
import 'planet_catalog_repository.dart';
import 'mission_repository.dart';
import 'mission_catalog_repository.dart';
import 'profile_repository.dart';
import 'universe_repository.dart';
import 'score_repository.dart';
import 'solar_question_repository.dart';

final firebaseReadyProvider = Provider<bool>((ref) => false);
final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) => FirebaseAuthService());
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());
final missionFunctionServiceProvider = Provider<MissionFunctionService>((ref) => MissionFunctionService());

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(
  ready: ref.watch(firebaseReadyProvider), service: ref.watch(firebaseAuthServiceProvider)));
final profileRepositoryProvider = Provider<ProfileRepository>((ref) => ProfileRepository(
  ready: ref.watch(firebaseReadyProvider), service: ref.watch(firestoreServiceProvider)));
final universeRepositoryProvider = Provider<UniverseRepository>((ref) => UniverseRepository(
  ready: ref.watch(firebaseReadyProvider), service: ref.watch(firestoreServiceProvider)));
final missionCatalogRepositoryProvider=Provider<MissionCatalogRepository>((ref)=>
  const MissionCatalogRepository());
final missionRepositoryProvider = Provider<MissionRepository>((ref) => MissionRepository(
  ready: ref.watch(firebaseReadyProvider), service: ref.watch(missionFunctionServiceProvider)));
final scoreRepositoryProvider = Provider<ScoreRepository>((ref) => ScoreRepository(
  ready: ref.watch(firebaseReadyProvider), service: ref.watch(firestoreServiceProvider)));
final planetCatalogServiceProvider = Provider<PlanetCatalogService>((ref) => const PlanetCatalogService());
final planetCatalogRepositoryProvider = Provider<PlanetCatalogRepository>((ref) =>
  PlanetCatalogRepository(ref.watch(planetCatalogServiceProvider)));

final authStateProvider = StreamProvider<AuthIdentity?>((ref) => ref.watch(authRepositoryProvider).authChanges());
final signedInUidProvider = Provider<String?>((ref) =>
    ref.watch(authStateProvider.select((auth) => auth.value?.uid)));
final profileProvider = StreamProvider<CosmoProfile?>((ref) async* {
  final user = await ref.watch(authStateProvider.future);
  if (user==null) {yield null;return;}
  yield* ref.watch(profileRepositoryProvider).watch(user.uid);
});
final myUniversesProvider = StreamProvider<List<Universe>>((ref) async* {
  final user = await ref.watch(authStateProvider.future);
  if (user==null) {yield [];return;}
  yield* ref.watch(universeRepositoryProvider).watchAll(user.uid);
});
final leaderboardProvider = StreamProvider.autoDispose<List<ScoreEntry>>((ref) {
  final uid = ref.watch(signedInUidProvider);
  if (uid == null) return Stream.value(const <ScoreEntry>[]);
  return ref.watch(scoreRepositoryProvider).top();
});

class LearningModeNotifier extends Notifier<String> {
  @override String build() {
    final saved=ref.watch(profileProvider).value?.mode;
    return saved=='junior'||saved=='explorer'? saved! : 'junior';
  }
  void set(String value) {
    if (value=='junior'||value=='explorer') state=value;
  }
}
final learningModeProvider = NotifierProvider<LearningModeNotifier,String>(LearningModeNotifier.new);

final solarQuestionRepositoryProvider=Provider<SolarQuestionRepository>((ref)=>
  const SolarQuestionRepository());

final spaceDiscoveryRepositoryProvider = Provider<SpaceDiscoveryRepository>((ref) =>
    const SpaceDiscoveryRepository());
