import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/score.dart';

class LeaderboardViewState {
  const LeaderboardViewState({required this.userId,required this.entries});
  final String? userId;
  final AsyncValue<List<ScoreEntry>> entries;
}

final leaderboardViewModelProvider=Provider.autoDispose<LeaderboardViewState>((ref){
  final uid=ref.watch(signedInUidProvider);
  return LeaderboardViewState(
    userId:uid,
    entries:uid==null ? const AsyncData(<ScoreEntry>[]) : ref.watch(leaderboardProvider));
});
