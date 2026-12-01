import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repositories/providers.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/profile_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref){
    final user=ref.watch(authStateProvider).value;
    final profile=ref.watch(profileProvider).value;
    final mode=ref.watch(learningModeProvider);
    return ListView(padding:const EdgeInsets.fromLTRB(18,12,18,30),children:[
      const CosmoHeader('Your Space Profile',subtitle:'Adult-managed account and learning settings'),
      const SizedBox(height:10),GlassCard(child:Column(children:[
        const CircleAvatar(radius:32,backgroundColor:CosmoColors.violet,
          child:Icon(Icons.person_rounded,size:39)),const SizedBox(height:12),
        Text(profile?.nickname??'Space Explorer',style:Theme.of(context).textTheme.titleLarge),
        Text(user?.email??'Visitor · progress is not saved',
          style:const TextStyle(color:CosmoColors.muted)),
      ])),const SizedBox(height:15),
      Text('Learning mode',style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:8),
      ModeSwitch(mode:mode,onChanged:(m) async {
        ref.read(learningModeProvider.notifier).set(m);
        if(user!=null){try{await ref.read(profileViewModelProvider.notifier).updateMode(m);}
        catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}}
      }),const SizedBox(height:15),
      GlassCard(onTap:()=>context.go('/universes'),child:const Row(children:[Icon(Icons.collections_bookmark,color:CosmoColors.cyan),
        SizedBox(width:12),Expanded(child:Text('My Universes')),Icon(Icons.chevron_right)])),
      const SizedBox(height:10),
      GlassCard(onTap:()=>context.go('/leaderboard'),child:const Row(children:[Icon(Icons.emoji_events,color:CosmoColors.amber),
        SizedBox(width:12),Expanded(child:Text('Verified Leaderboard')),Icon(Icons.chevron_right)])),
      const SizedBox(height:18),
      CosmoButton(label:user==null?'Adult Sign In':'Sign Out',primary:user==null,
        onPressed:()async{if(user==null){context.push('/sign-in');return;}
          await ref.read(authViewModelProvider.notifier).signOut();
          if(context.mounted)context.go('/');}),
      const SizedBox(height:20),
      const Text('CosmoKids is an educational project. It collects an adult account email and a nickname, not children’s real names.',
        textAlign:TextAlign.center,style:TextStyle(color:CosmoColors.muted,fontSize:11)),
    ]);
  }
}
