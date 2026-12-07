import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
class ProfilePageState {
  const ProfilePageState({required this.nickname,required this.email,
    required this.signedIn,required this.mode});
  final String nickname;
  final String? email;
  final bool signedIn;
  final String mode;
}
final profilePageViewModelProvider=Provider<ProfilePageState>((ref){
  final auth=ref.watch(authStateProvider).value;
  final profile=ref.watch(profileProvider).value;
  return ProfilePageState(nickname:profile?.nickname??'Space Explorer',
    email:auth?.email,signedIn:auth!=null,mode:ref.watch(learningModeProvider));
});

class ProfileViewModel extends AsyncNotifier<void> {
  @override Future<void> build() async {}
  Future<void> changeMode(String newMode) async {
    final previous = ref.read(learningModeProvider);
    ref.read(learningModeProvider.notifier).set(newMode);
    try {
      await updateMode(newMode);
    } catch (_) {
      ref.read(learningModeProvider.notifier).set(previous);
      rethrow;
    }
  }
  Future<void> updateMode(String newMode) async {
    final user=ref.read(authStateProvider).value;
    if(user==null) return;
    state=const AsyncLoading();
    state=await AsyncValue.guard(() => ref.read(profileRepositoryProvider).setMode(user.uid,newMode));
    if(state.hasError) throw state.error!;
  }
}
final profileViewModelProvider=AsyncNotifierProvider<ProfileViewModel,void>(ProfileViewModel.new);
