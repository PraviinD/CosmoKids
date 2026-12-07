import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/space_discovery.dart';

/// ViewModel for the daily featured object. A day is the device's *local*
/// calendar day; no account, network request or background work is required.
class DailyDiscoveryViewModel extends Notifier<SpaceDiscovery> {
  Timer? _midnightTimer;

  @override
  SpaceDiscovery build() {
    ref.onDispose(() => _midnightTimer?.cancel());
    _scheduleNextDay();
    return ref.read(spaceDiscoveryRepositoryProvider).forDate(DateTime.now());
  }

  void refresh() {
    state = ref.read(spaceDiscoveryRepositoryProvider).forDate(DateTime.now());
    _scheduleNextDay();
  }

  void _scheduleNextDay() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(nextMidnight.difference(now) + const Duration(seconds: 1), refresh);
  }
}

final dailyDiscoveryViewModelProvider =
    NotifierProvider<DailyDiscoveryViewModel, SpaceDiscovery>(DailyDiscoveryViewModel.new);
