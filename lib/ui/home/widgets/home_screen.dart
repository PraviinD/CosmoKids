import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repositories/providers.dart';
import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref){
    final profile=ref.watch(profileProvider).value;
    final user=ref.watch(authStateProvider).value;
    return ListView(padding:const EdgeInsets.fromLTRB(20,20,20,32),children:[
      Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Welcome to space',style:TextStyle(color:CosmoColors.muted,fontSize:12)),
        Text('Hi, ${profile?.nickname??'Explorer'} 👋',style:Theme.of(context).textTheme.headlineMedium),
      ])),GlassCard(padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),child:Row(children:[
        const Icon(Icons.stars_rounded,color:CosmoColors.amber,size:20),const SizedBox(width:5),
        Text(user==null?'Practice':'Space Crew',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),
      ]))]),const SizedBox(height:20),
      Container(height:184,decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),
        gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
          colors:[Color(0xff6335da),Color(0xffcb39c5),Color(0xffef8d35)])),
        child:Stack(children:[
          Positioned(right:-32,bottom:-25,child:Transform.rotate(angle:-.24,child:const PlanetOrb(name:'Jupiter',diameter:160))),
          Positioned(left:20,top:20,right:145,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Text('PLANET OF THE DAY',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900,letterSpacing:1.5)),
            const SizedBox(height:6),const Text('Jupiter',style:TextStyle(fontSize:32,fontWeight:FontWeight.w900)),
            const SizedBox(height:6),const Text('The giant with a storm bigger than Earth!',style:TextStyle(fontSize:13)),
            const SizedBox(height:14),
            FilledButton(onPressed:()=>context.go('/planet/Jupiter'),
              style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xff652bd0)),
              child:const Text('Explore →',style:TextStyle(fontWeight:FontWeight.w900))),
          ]))])),
      const SizedBox(height:20),
      Text('Your space station',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:12),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,
        childAspectRatio:1.42,crossAxisSpacing:12,mainAxisSpacing:12,children:[
          _Tile(icon:Icons.public,title:'Solar System',sub:'Explore 8 planets',color:CosmoColors.cyan,onTap:()=>context.go('/solar')),
          _Tile(icon:Icons.auto_awesome,title:'Build Universe',sub:'Create orbiting worlds',color:CosmoColors.violet,onTap:()=>context.go('/builder')),
          _Tile(icon:Icons.rocket_launch,title:'Space Missions',sub:'Three fun challenges',color:Colors.orange,onTap:()=>context.go('/missions')),
          _Tile(icon:Icons.emoji_events,title:'Leaderboard',sub:'Verified space points',color:CosmoColors.amber,onTap:()=>context.go('/leaderboard')),
        ]),
      const SizedBox(height:18),
      GlassCard(child:Row(children:[
        const CircleAvatar(radius:24,backgroundColor:Color(0xff533c91),child:Icon(Icons.school_rounded,color:CosmoColors.amber)),
        const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Start a space mission!',style:TextStyle(fontWeight:FontWeight.bold)),
          Text(user==null?'Play in visitor mode. Sign in to earn points.':'Earn stars and improve your rank.',
            style:const TextStyle(fontSize:12,color:CosmoColors.muted)),
        ])),IconButton(onPressed:()=>context.go('/missions'),icon:const Icon(Icons.arrow_forward_ios_rounded)),
      ])),
    ]);
  }
}
class _Tile extends StatelessWidget {
  const _Tile({required this.icon,required this.title,required this.sub,required this.color,required this.onTap});
  final IconData icon;final String title,sub;final Color color;final VoidCallback onTap;
  @override Widget build(BuildContext context)=>GlassCard(onTap:onTap,child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    CircleAvatar(backgroundColor:color.withValues(alpha:.2),child:Icon(icon,color:color)),
    Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14)),
      Text(sub,style:const TextStyle(fontSize:11,color:CosmoColors.muted),maxLines:2),
    ])
  ]));
}
