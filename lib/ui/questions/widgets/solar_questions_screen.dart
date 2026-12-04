import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/solar_quiz_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';

/// Optional offline, adaptive Solar System practice: no user account, no
/// network traffic, no secret and no client-controlled leaderboard updates.
class SolarQuestionsScreen extends ConsumerWidget {
  const SolarQuestionsScreen({super.key});

  @override Widget build(BuildContext context,WidgetRef ref) {
    final quiz=ref.watch(solarQuizViewModelProvider);
    return ListView(padding:const EdgeInsets.fromLTRB(18,14,18,32),children:[
      Row(children:[
        IconButton(tooltip:'Return to missions',onPressed:()=>context.go('/missions'),
          icon:const Icon(Icons.arrow_back)),
        const Expanded(child:CosmoHeader('Discovery Questions',
          subtitle:'Learn the Solar System from easy to hard')),
      ]),
      const SizedBox(height:12),
      const GlassCard(child:Text('Offline AI-assisted question bank, reviewed for astronomy facts. '
        'Answer correctly to unlock harder questions. Practice only — no ranked points.',
        style:TextStyle(fontSize:12,color:CosmoColors.muted))),
      const SizedBox(height:14),
      quiz.when(
        loading:()=>const Center(child:CircularProgressIndicator()),
        error:(error,_)=>GlassCard(child:Text('Could not load practice questions: $error')),
        data:(session) {
          if(session.complete) {
            return Column(children:[
              const SizedBox(height:24),
              const Icon(Icons.emoji_events,color:CosmoColors.amber,size:64),
              const SizedBox(height:12),
              Text('Solar System Master!',style:Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height:8),
              Text('You completed all ${session.correctCount} questions across three levels.'),
              const SizedBox(height:20),
              CosmoButton(label:'Practice again',icon:Icons.refresh,
                onPressed:()=>ref.read(solarQuizViewModelProvider.notifier).restart()),
            ]);
          }
          final question=session.question!;
          final label=switch(question.difficulty){
            'easy'=>'Easy','medium'=>'Medium',_=>'Hard'};
          final correct=session.answeredCorrectly;
          return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
              Chip(label:Text('$label level')),
              const Spacer(),
              Text('Question ${session.index+1} of ${session.questions.length}',
                style:const TextStyle(color:CosmoColors.muted,fontSize:12)),
            ]),
            const SizedBox(height:10),
            LinearProgressIndicator(value:session.progress,minHeight:8,
              borderRadius:BorderRadius.circular(10)),
            const SizedBox(height:16),
            GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(question.prompt,style:Theme.of(context).textTheme.titleLarge),
              const SizedBox(height:18),
              for(var i=0;i<question.options.length;i++) Padding(
                padding:const EdgeInsets.only(bottom:8),
                child:OutlinedButton(
                  onPressed:correct?null:()=>ref.read(solarQuizViewModelProvider.notifier).choose(i),
                  style:OutlinedButton.styleFrom(
                    alignment:Alignment.centerLeft,
                    side:BorderSide(color:session.chosenIndex==i?CosmoColors.cyan:CosmoColors.muted),
                    padding:const EdgeInsets.all(14)),
                  child:Text(question.options[i]),
                )),
              if(session.attempted)...[
                const SizedBox(height:12),
                Text(correct?'Correct!':'Not quite — try again.',
                  style:const TextStyle(fontWeight:FontWeight.bold,color:CosmoColors.amber)),
                if(correct)...[
                  const SizedBox(height:6),
                  Text(question.explanation,style:const TextStyle(color:CosmoColors.muted)),
                ],
              ],
            ])),
            const SizedBox(height:14),
            CosmoButton(label:session.index==session.questions.length-1?'Finish':'Next Question',
              icon:Icons.arrow_forward, onPressed:correct
                ?()=>ref.read(solarQuizViewModelProvider.notifier).next():null),
          ]);
        }),
    ]);
  }
}
