import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
class ProfileViewModel extends AsyncNotifier<void> {
  @override Future<void> build() async {}
  Future<void> updateMode(String newMode) async {
    final user=ref.read(authStateProvider).value;
    if(user==null) return;
    state=const AsyncLoading();
    state=await AsyncValue.guard(() => ref.read(profileRepositoryProvider).setMode(user.uid,newMode));
    if(state.hasError) throw state.error!;
  }
}
final profileViewModelProvider=AsyncNotifierProvider<ProfileViewModel,void>(ProfileViewModel.new);
