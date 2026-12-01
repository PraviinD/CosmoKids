import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';

// ViewModel for the saved-universes feature. The View never accesses Firestore.
class UniversesViewModel extends AsyncNotifier<void> {
  @override Future<void> build() async {}
  Future<void> delete(String universeId) async {
    final user=ref.read(authStateProvider).value;
    if(user==null) throw StateError('Sign in to manage universes.');
    state=const AsyncLoading();
    state=await AsyncValue.guard(() => ref.read(universeRepositoryProvider).delete(user.uid,universeId));
    if(state.hasError) throw state.error!;
  }
}
final universesViewModelProvider=AsyncNotifierProvider<UniversesViewModel,void>(UniversesViewModel.new);
