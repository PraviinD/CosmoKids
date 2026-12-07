import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/mission.dart';

final missionSignedInProvider = Provider<bool>((ref) =>
    ref.watch(authStateProvider).value != null);

const Object _unchanged = Object();

/// The mission's question, selection and submission result are ViewModel
/// state, not mutable widget fields. The View only forwards input commands.
class MissionPracticeState {
  const MissionPracticeState({
    required this.kind,
    required this.mode,
    required this.mission,
    required this.ordered,
    required this.choices,
    required this.questionCount,
    this.selected,
    this.submitting = false,
    this.status = '',
  });

  final MissionKind kind;
  final String mode;
  final Mission mission;
  final List<String> ordered;
  final List<String> choices;
  final int questionCount;
  final String? selected;
  final bool submitting;
  final String status;

  MissionPracticeState copyWith({
    List<String>? ordered,
    Object? selected = _unchanged,
    bool? submitting,
    String? status,
  }) => MissionPracticeState(
      kind: kind,
      mode: mode,
      mission: mission,
      ordered: ordered ?? this.ordered,
      choices: choices,
      questionCount: questionCount,
      selected: identical(selected, _unchanged) ? this.selected : selected as String?,
      submitting: submitting ?? this.submitting,
      status: status ?? this.status,
    );
}

class MissionsViewModel extends Notifier<MissionPracticeState> {
  final Random _random = Random();
  final Map<String, String> _previousQuestions = {};

  @override
  MissionPracticeState build() {
    // Profile mode may load asynchronously after the screen opens.
    ref.listen<String>(learningModeProvider, (previous, next) {
      if (next != state.mode && !state.submitting) {
        state = _newQuestion(kind: state.kind, mode: next);
      }
    });
    return _newQuestion(kind: MissionKind.order, mode: ref.read(learningModeProvider));
  }

  MissionPracticeState _newQuestion({required MissionKind kind, required String mode}) {
    final bank = ref.read(missionCatalogRepositoryProvider).questionsFor(kind, mode);
    if (bank.isEmpty) throw StateError('Mission catalogue is empty.');
    final key = '${kind.name}-$mode';
    final previous = _previousQuestions[key];
    final candidates = bank.where((m) => m.id != previous).toList();
    final available = candidates.isEmpty ? bank : candidates;
    final mission = available[_random.nextInt(available.length)];
    _previousQuestions[key] = mission.id;

    final ordered = List<String>.of(mission.answers);
    final choices = List<String>.of(mission.answers)..shuffle(_random);
    if (kind == MissionKind.order) {
      ordered.shuffle(_random);
      if (ordered.join('|') == mission.correct.join('|') && ordered.length > 1) {
        ordered.add(ordered.removeAt(0));
      }
    }
    return MissionPracticeState(
      kind: kind, mode: mode, mission: mission,
      ordered: List<String>.unmodifiable(ordered),
      choices: List<String>.unmodifiable(choices),
      questionCount: bank.length,
    );
  }

  void switchKind(MissionKind next) {
    if (state.submitting) return;
    state = _newQuestion(kind: next, mode: state.mode);
  }

  void nextQuestion() {
    if (state.submitting) return;
    state = _newQuestion(kind: state.kind, mode: state.mode);
  }

  void movePlanet(int from, int to) {
    if (state.submitting || from < 0 || from >= state.ordered.length ||
        to < 0 || to >= state.ordered.length || from == to) {
      return;
    }
    final ordered = List<String>.of(state.ordered);
    ordered.insert(to, ordered.removeAt(from));
    state = state.copyWith(ordered: List<String>.unmodifiable(ordered), status: '');
  }

  void reorder(int oldIndex, int newIndex) {
    // Flutter's onReorder target is one position *after* when moving down.
    movePlanet(oldIndex, newIndex > oldIndex ? newIndex - 1 : newIndex);
  }

  void select(String option) {
    if (state.submitting || !state.choices.contains(option)) return;
    state = state.copyWith(selected: option, status: '');
  }

  Future<void> check() async {
    if (state.submitting) return;
    final current = state;
    final answer = current.kind == MissionKind.order
        ? List<String>.of(current.ordered)
        : <String>[?current.selected];
    if (answer.length != current.mission.correct.length) {
      state = state.copyWith(status: 'Select an answer first.');
      return;
    }
    if (!ref.read(missionCatalogRepositoryProvider).isCorrect(current.mission, answer)) {
      state = state.copyWith(status: 'Not quite! Review the planet facts and try again.');
      return;
    }
    if (ref.read(authStateProvider).value == null) {
      state = state.copyWith(status: 'Correct! Great exploring! Sign in to earn ranked points.');
      return;
    }

    state = state.copyWith(submitting: true);
    try {
      final result = await ref.read(missionRepositoryProvider).submit(
          current.kind, current.mode, current.mission.id, answer);
      if (!ref.mounted) return;
      state = state.copyWith(
        submitting: false,
        status: !result.correct
            ? 'The server did not verify this answer. Please try again.'
            : result.alreadyCompleted
                ? 'Correct! You already earned points for this mission and level.'
                : 'Correct! You earned ${result.earned} verified points!',
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(submitting: false,
        status: 'Your answer is correct, but points could not be recorded: $error');
    }
  }
}

final missionsViewModelProvider =
    NotifierProvider<MissionsViewModel, MissionPracticeState>(MissionsViewModel.new);
