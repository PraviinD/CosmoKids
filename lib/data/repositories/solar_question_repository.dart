import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/solar_question.dart';

/// Local, curated AI-assisted question bank. No external AI API, secret, or
/// network call is needed to load or answer practice questions.
class SolarQuestionRepository {
  const SolarQuestionRepository();

  Future<List<SolarQuestion>> load() async {
    final jsonText=await rootBundle.loadString('assets/data/solar_question_bank.json');
    return parse(jsonText);
  }

  static List<SolarQuestion> parse(String jsonText) {
    final decoded=jsonDecode(jsonText);
    if(decoded is! Map<String,dynamic> || decoded['version']!=1 ||
       decoded['questions'] is! List) {
      throw const FormatException('Unsupported Solar System question bank.');
    }
    final raw=decoded['questions'] as List;
    if(raw.length<3 || raw.length>200) {
      throw const FormatException('Unexpected number of questions.');
    }
    final questions=<SolarQuestion>[];
    final seen=<String>{};
    var lastLevel=0;
    for(final value in raw) {
      if(value is! Map<String,dynamic>) {
        throw const FormatException('Malformed question entry.');
      }
      final question=SolarQuestion.fromJson(value);
      if(!seen.add(question.id)) throw const FormatException('Duplicate question ID.');
      final currentLevel=SolarQuestion.difficulties.indexOf(question.difficulty);
      if(currentLevel<lastLevel) throw const FormatException('Questions must progress easy to hard.');
      lastLevel=currentLevel;
      questions.add(question);
    }
    for(final level in SolarQuestion.difficulties) {
      if(!questions.any((q)=>q.difficulty==level)) {
        throw const FormatException('A difficulty level has no questions.');
      }
    }
    return List<SolarQuestion>.unmodifiable(questions);
  }
}
