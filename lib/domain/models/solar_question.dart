/// A vetted offline practice question. Never use this client-side answer key
/// to award Firebase leaderboard points.
class SolarQuestion {
  const SolarQuestion({required this.id,required this.difficulty,
    required this.prompt,required this.options,required this.answerIndex,
    required this.explanation});

  final String id;
  final String difficulty;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  static const difficulties = ['easy','medium','hard'];

  factory SolarQuestion.fromJson(Map<String,dynamic> json) {
    final id=json['id'];
    final difficulty=json['difficulty'];
    final prompt=json['prompt'];
    final explanation=json['explanation'];
    final rawOptions=json['options'];
    final answerIndex=json['answerIndex'];
    if(id is! String || id.isEmpty || id.length>50 ||
       difficulty is! String || !difficulties.contains(difficulty) ||
       prompt is! String || prompt.isEmpty || prompt.length>240 ||
       explanation is! String || explanation.isEmpty || explanation.length>500 ||
       rawOptions is! List || rawOptions.length!=4 ||
       !rawOptions.every((value)=>value is String && value.isNotEmpty && value.length<=150) ||
       rawOptions.toSet().length!=4 ||
       answerIndex is! int || answerIndex<0 || answerIndex>=4) {
      throw const FormatException('Question bank contains invalid question data.');
    }
    return SolarQuestion(id:id,difficulty:difficulty,prompt:prompt,
      options:List<String>.unmodifiable(rawOptions.cast<String>()),
      answerIndex:answerIndex,explanation:explanation);
  }
}
