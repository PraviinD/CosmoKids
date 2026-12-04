import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/solar_question.dart';
import '../../../data/repositories/providers.dart';

class SolarQuizState {
  const SolarQuizState({required this.questions,required this.index,
    required this.correctCount,this.chosenIndex});
  final List<SolarQuestion> questions;
  final int index;
  final int correctCount;
  final int? chosenIndex;

  bool get complete => index>=questions.length;
  SolarQuestion? get question => complete ? null : questions[index];
  bool get answeredCorrectly => !complete && chosenIndex==question!.answerIndex;
  bool get attempted => chosenIndex!=null;
  String get difficulty => complete ? 'hard' : question!.difficulty;
  double get progress => questions.isEmpty ? 0 : index/questions.length;

  SolarQuizState copyWith({int? index,int? correctCount,int? chosenIndex,
    bool clearChoice=false}) => SolarQuizState(questions:questions,
    index:index??this.index,correctCount:correctCount??this.correctCount,
    chosenIndex:clearChoice?null:(chosenIndex??this.chosenIndex));
}

class SolarQuizViewModel extends AsyncNotifier<SolarQuizState> {
  @override
  FutureOr<SolarQuizState> build() async {
    final bank=await ref.read(solarQuestionRepositoryProvider).load();
    return SolarQuizState(questions:bank,index:0,correctCount:0);
  }

  /// Incorrect answers never advance difficulty. Once the correct answer is
  /// selected, the user unlocks the next question via next().
  void choose(int choice) {
  final current = state.value;

  if (current == null ||
      current.complete ||
      current.answeredCorrectly ||
      choice < 0 ||
      choice >= current.question!.options.length) {
    return;
  }

  state = AsyncData(current.copyWith(chosenIndex: choice));
}

  void next() {
    final current=state.value;
    if(current==null || current.complete || !current.answeredCorrectly)return;
    state=AsyncData(current.copyWith(index:current.index+1,
      correctCount:current.correctCount+1,clearChoice:true));
  }

  Future<void> restart() async {
    final current=state.value;
    if(current!=null) {
      state=AsyncData(SolarQuizState(questions:current.questions,index:0,correctCount:0));
    }
  }
}
final solarQuizViewModelProvider=AsyncNotifierProvider<SolarQuizViewModel,SolarQuizState>(
  SolarQuizViewModel.new);
