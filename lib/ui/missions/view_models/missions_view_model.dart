import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/mission.dart';
import '../../../domain/models/score.dart';

final missionSignedInProvider=Provider<bool>((ref)=>
  ref.watch(authStateProvider).value!=null);

class MissionsViewModel extends AsyncNotifier<MissionResult?> {
  List<Mission> questionsFor(MissionKind kind,String mode)=>
    ref.read(missionCatalogRepositoryProvider).questionsFor(kind,mode);
  bool checkAnswer(Mission mission,List<String> answers)=>
    ref.read(missionCatalogRepositoryProvider).isCorrect(mission,answers);
  void setLearningMode(String newMode)=>
    ref.read(learningModeProvider.notifier).set(newMode);
  @override Future<MissionResult?> build() async => null;
  Future<MissionResult> submit(MissionKind kind,String mode,String questionId,List<String> answer) async {
    if(ref.read(authStateProvider).value==null) throw StateError('Sign in to earn points.');
    state=const AsyncLoading();
    state=await AsyncValue.guard(() => ref.read(missionRepositoryProvider).submit(kind,mode,questionId,answer));
    if(state.hasError) throw state.error!;
    return state.requireValue!;
  }
}
final missionsViewModelProvider=AsyncNotifierProvider<MissionsViewModel,MissionResult?>(MissionsViewModel.new);
