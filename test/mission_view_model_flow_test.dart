import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cosmokids/domain/models/mission.dart';
import 'package:cosmokids/ui/missions/view_models/missions_view_model.dart';

void main() {
  test('mission ViewModel owns questions, choice and status', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final vm = container.read(missionsViewModelProvider.notifier);
    expect(container.read(missionsViewModelProvider).mode, 'junior');

    vm.switchKind(MissionKind.match);
    final practice = container.read(missionsViewModelProvider);
    expect(practice.kind, MissionKind.match);
    expect(practice.questionCount, greaterThan(1));
    vm.select(practice.mission.correct.first);
    expect(container.read(missionsViewModelProvider).selected,
        practice.mission.correct.first);
    await vm.check();
    expect(container.read(missionsViewModelProvider).status,
        contains('Sign in to earn ranked points'));
  });

  test('new question does not repeat the immediately previous question', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final vm = container.read(missionsViewModelProvider.notifier);
    vm.switchKind(MissionKind.orbit);
    final firstId = container.read(missionsViewModelProvider).mission.id;
    vm.nextQuestion();
    final secondId = container.read(missionsViewModelProvider).mission.id;
    expect(secondId, isNot(firstId));
  });
}
