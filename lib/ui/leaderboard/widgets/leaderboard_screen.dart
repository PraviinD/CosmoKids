import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/leaderboard_view_model.dart';
import '../../../domain/models/score.dart';
import '../../core/widgets/cosmo_theme.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref){
    final leaderboard=ref.watch(leaderboardViewModelProvider);
    final userId=leaderboard.userId;
    final entries=leaderboard.entries;
    return ListView(padding:const EdgeInsets.fromLTRB(18,14,18,28),children:[
      const CosmoHeader('🏆 Leaderboard',subtitle:'Top space explorers · all-time verified points'),
      if(userId==null)...[
        const GlassCard(child:Text('Sign in to see live rankings. Only space nicknames appear here.')),
        const SizedBox(height:12),CosmoButton(label:'Adult Sign In',onPressed:()=>context.push('/sign-in')),
      ] else entries.when(data:(scores){
        if(scores.isEmpty)return const GlassCard(child:Text('No verified scores yet. Be the first to complete a mission!'));
        return Column(children:[
          const SizedBox(height:8),
          if(scores.length>=3)Row(crossAxisAlignment:CrossAxisAlignment.end,children:[
            Expanded(child:_Podium(entry:scores[1],rank:2,height:80)),
            Expanded(child:_Podium(entry:scores[0],rank:1,height:110)),
            Expanded(child:_Podium(entry:scores[2],rank:3,height:65)),
          ]),
          const SizedBox(height:16),
          for(var i=0;i<scores.length;i++) Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(
            borderColor:scores[i].uid==userId?CosmoColors.violet:null,
            padding:const EdgeInsets.symmetric(horizontal:13,vertical:14),
            child:Row(children:[
              SizedBox(width:37,child:Text('${i+1}',style:TextStyle(fontWeight:FontWeight.w900,fontSize:20,
                color:i<3?CosmoColors.amber:Colors.white))),
              Expanded(child:Text(scores[i].uid==userId?'${scores[i].nickname} (You)':scores[i].nickname,
                overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.bold))),
              Text('${scores[i].totalPoints} ⭐',style:const TextStyle(color:CosmoColors.amber,fontWeight:FontWeight.w800)),
            ]))),
          const SizedBox(height:15),
          const Text('Nicknames only · points awarded only by a trusted server',
            style:TextStyle(color:CosmoColors.muted,fontSize:11),textAlign:TextAlign.center),
        ]);
      },loading:()=>const Center(child:CircularProgressIndicator()),
        error:(e,_)=>GlassCard(child:Text('Rankings are unavailable: $e'))),
    ]);
  }
}
class _Podium extends StatelessWidget{
  const _Podium({required this.entry,required this.rank,required this.height});
  final ScoreEntry entry;final int rank;final double height;
  @override Widget build(BuildContext context)=>Column(children:[
    Icon(Icons.emoji_events,color:rank==1?CosmoColors.amber:rank==2?const Color(0xffd1d5db):const Color(0xffcc895d),size:30),
    const SizedBox(height:4),Text(entry.nickname,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,fontWeight:FontWeight.bold)),
    Text('${entry.totalPoints} ⭐',style:const TextStyle(fontSize:12,color:CosmoColors.amber)),
    const SizedBox(height:7),Container(height:height,margin:const EdgeInsets.symmetric(horizontal:5),
      width:double.infinity,alignment:Alignment.center,
      decoration:BoxDecoration(borderRadius:const BorderRadius.vertical(top:Radius.circular(13)),
        gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
          colors:[rank==1?const Color(0xffc89332):const Color(0xff56448e),const Color(0xff241c4d)])),
      child:Text('$rank',style:const TextStyle(fontSize:30,fontWeight:FontWeight.w900))),
  ]);
}
