import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';

class HomeViewState {
  const HomeViewState({required this.nickname,required this.signedIn});
  final String nickname;
  final bool signedIn;
}

final homeViewModelProvider=Provider<HomeViewState>((ref){
  final user=ref.watch(authStateProvider).value;
  final profile=ref.watch(profileProvider).value;
  return HomeViewState(nickname:profile?.nickname??'Explorer',signedIn:user!=null);
});
