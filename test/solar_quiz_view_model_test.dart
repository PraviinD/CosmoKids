import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cosmokids/data/repositories/providers.dart';
import 'package:cosmokids/data/repositories/solar_question_repository.dart';
import 'package:cosmokids/domain/models/solar_question.dart';
import 'package:cosmokids/ui/questions/view_models/solar_quiz_view_model.dart';

class _FakeQuestions extends SolarQuestionRepository {
  const _FakeQuestions();
  @override Future<List<SolarQuestion>> load() async => const [
    SolarQuestion(id:'q1',difficulty:'easy',prompt:'Closest planet?',
      options:['Earth','Mercury','Venus','Mars'],answerIndex:1,
      explanation:'Mercury is closest.'),
    SolarQuestion(id:'q2',difficulty:'medium',prompt:'Hottest planet?',
      options:['Mercury','Venus','Earth','Mars'],answerIndex:1,
      explanation:'Venus is hottest.'),
    SolarQuestion(id:'q3',difficulty:'hard',prompt:'Why are seasons?',
      options:['Distance','Axial tilt','Moon phases','Comets'],answerIndex:1,
      explanation:'Earth is tilted.'),
  ];
}

void main() {
  test('questions progress easy to medium to hard after correct answers',() async {
    final container=ProviderContainer(overrides:[
      solarQuestionRepositoryProvider.overrideWithValue(const _FakeQuestions()),
    ]);
    addTearDown(container.dispose);
    await container.read(solarQuizViewModelProvider.future);
    final vm=container.read(solarQuizViewModelProvider.notifier);
    var state=container.read(solarQuizViewModelProvider).requireValue;
    expect(state.difficulty,'easy');
    vm.choose(1);
    vm.next();
    state=container.read(solarQuizViewModelProvider).requireValue;
    expect(state.difficulty,'medium');
    vm.choose(1);vm.next();
    expect(container.read(solarQuizViewModelProvider).requireValue.difficulty,'hard');
  });

  test('wrong answers cannot advance to harder questions',() async {
    final container=ProviderContainer(overrides:[
      solarQuestionRepositoryProvider.overrideWithValue(const _FakeQuestions()),
    ]);
    addTearDown(container.dispose);
    await container.read(solarQuizViewModelProvider.future);
    final vm=container.read(solarQuizViewModelProvider.notifier);
    vm.choose(0);vm.next();
    final state=container.read(solarQuizViewModelProvider).requireValue;
    expect(state.index,0);
    expect(state.answeredCorrectly,false);
  });

  test('quiz completes and restart resets its progress',() async {
    final container=ProviderContainer(overrides:[
      solarQuestionRepositoryProvider.overrideWithValue(const _FakeQuestions()),
    ]);
    addTearDown(container.dispose);
    await container.read(solarQuizViewModelProvider.future);
    final vm=container.read(solarQuizViewModelProvider.notifier);
    for(var i=0;i<3;i++){vm.choose(1);vm.next();}
    expect(container.read(solarQuizViewModelProvider).requireValue.complete,true);
    expect(container.read(solarQuizViewModelProvider).requireValue.correctCount,3);
    await vm.restart();
    final reset=container.read(solarQuizViewModelProvider).requireValue;
    expect(reset.index,0);
    expect(reset.correctCount,0);
  });

  test('rejects malformed bank and duplicate question IDs',(){
    expect(()=>SolarQuestionRepository.parse('{}'),throwsFormatException);
    final item={'id':'x','difficulty':'easy','prompt':'Sample?',
      'options':['a','b','c','d'],'answerIndex':0,'explanation':'Because.'};
    final duplicate=jsonEncode({'version':1,'questions':[item,item]});
    expect(()=>SolarQuestionRepository.parse(duplicate),throwsFormatException);
  });

  test('real bundled question bank has all three levels',() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final questions=await const SolarQuestionRepository().load();
    expect(questions.length,greaterThanOrEqualTo(30));
    expect(questions.first.difficulty,'easy');
    expect(questions.last.difficulty,'hard');
  });
}
