import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';

class AuthFormState {
  const AuthFormState({required this.ready,required this.mode});
  final bool ready;
  final String mode;
}
final authFormViewModelProvider=Provider<AuthFormState>((ref)=>
  AuthFormState(ready:ref.watch(firebaseReadyProvider),mode:ref.watch(learningModeProvider)));

class AuthViewModel extends AsyncNotifier<void> {
  @override FutureOr<void> build() {}
  void setMode(String newMode) => ref.read(learningModeProvider.notifier).set(newMode);
  Future<void> signIn(String email,String password) async {
    state=const AsyncLoading();
    state=await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signIn(email,password);
    });
    if (state.hasError) throw state.error!;
  }
  Future<void> signUp(String email,String password,String nickname,String mode) async {
    state=const AsyncLoading();
    state=await AsyncValue.guard(() async {
      final result=await ref.read(authRepositoryProvider).signUp(email,password);
      final uid=result.user?.uid;
      if (uid==null) throw StateError('Account was not created.');
      await ref.read(profileRepositoryProvider).create(uid,nickname,mode);
    });
    if (state.hasError) throw state.error!;
  }
  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();
}
final authViewModelProvider = AsyncNotifierProvider<AuthViewModel,void>(AuthViewModel.new);
