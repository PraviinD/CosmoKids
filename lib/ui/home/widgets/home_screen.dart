import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/home_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';
import 'daily_discovery_card.dart';
import '../view_models/daily_discovery_view_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  @override void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  @override void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(dailyDiscoveryViewModelProvider.notifier).refresh();
    }
  }
  @override Widget build(BuildContext context) {
    final home=ref.watch(homeViewModelProvider);
    final discovery=ref.watch(dailyDiscoveryViewModelProvider);
    return ListView(padding:const EdgeInsets.fromLTRB(20,20,20,32),children:[
      Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Welcome to space',style:TextStyle(color:CosmoColors.muted,fontSize:12)),
        Text('Hi, ${home.nickname} 👋',style:Theme.of(context).textTheme.headlineMedium),
      ])),GlassCard(padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),child:Row(children:[
        const Icon(Icons.stars_rounded,color:CosmoColors.amber,size:20),const SizedBox(width:5),
        Text(!home.signedIn?'Practice':'Space Crew',style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),
      ]))]),const SizedBox(height:20),
      DailyDiscoveryCard(item: discovery,
        onDiscover: () => context.go('/discovery/${discovery.id}')),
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
          Text(!home.signedIn?'Play in visitor mode. Sign in to earn points.':'Earn stars and improve your rank.',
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
