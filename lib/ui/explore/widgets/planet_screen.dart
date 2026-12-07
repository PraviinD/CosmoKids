import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/view_models/profile_view_model.dart';
import '../view_models/planet_view_model.dart';

import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class PlanetScreen extends ConsumerWidget {
  const PlanetScreen({required this.name,super.key});
  final String name;
  @override Widget build(BuildContext context, WidgetRef ref) {
    final details=ref.watch(planetViewModelProvider(name));
    final planet=details.planet;
    final mode=details.mode;
    return ListView(padding:const EdgeInsets.fromLTRB(18,14,18,36),children:[
      Row(children:[IconButton(onPressed:()=>context.go('/solar'),icon:const Icon(Icons.arrow_back)),
        const Spacer(),Chip(label:Text('${planet.order}${_suffix(planet.order)} from the Sun'),
          backgroundColor:CosmoColors.amber.withValues(alpha:.14),side:BorderSide.none),
      ]),
      Center(child:PlanetOrb(name:planet.name,diameter:162)),
      Text(planet.name,style:Theme.of(context).textTheme.headlineLarge,textAlign:TextAlign.center),
      Text(planet.kind,style:const TextStyle(color:CosmoColors.muted),textAlign:TextAlign.center),
      const SizedBox(height:18),
      ModeSwitch(mode:mode,onChanged:(v) async {
        try {
          await ref.read(profileViewModelProvider.notifier).changeMode(v);
        } catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save learning mode: $error')));
          }
        }
      }),
      const SizedBox(height:18),
      Text(mode=='junior'?planet.descriptionJunior:planet.descriptionExplorer,
        style:const TextStyle(fontSize:16,height:1.45),textAlign:TextAlign.center),
      const SizedBox(height:18),
      Row(children:[Expanded(child:_Fact(icon:Icons.circle_outlined,label:'Diameter',value:'${planet.diameterKm} km')),
        const SizedBox(width:10),Expanded(child:_Fact(icon:Icons.event_repeat,label:'Year',value:planet.year))]),
      const SizedBox(height:10),
      Row(children:[Expanded(child:_Fact(icon:Icons.mode_night_outlined,label:'Moons*',value:'${planet.moons}')),
        const SizedBox(width:10),Expanded(child:_Fact(icon:Icons.public,label:'Type',value:planet.kind))]),
      const SizedBox(height:16),
      GlassCard(borderColor:CosmoColors.amber.withValues(alpha:.3),child:Row(children:[
        const Icon(Icons.auto_awesome,color:CosmoColors.amber),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Fun Fact',style:TextStyle(color:CosmoColors.amber,fontWeight:FontWeight.bold)),
          Text(planet.funFact),
        ])),
      ])),
      const SizedBox(height:12),
      GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Size compared with Earth',style:TextStyle(fontWeight:FontWeight.bold)),
        const SizedBox(height:8),
        Row(children:[const PlanetOrb(name:'Earth',diameter:29),const SizedBox(width:8),
          PlanetOrb(name:planet.name,diameter:(29*(planet.diameterKm/12742)).clamp(12,80).toDouble()),
          const Spacer(),Text('${(planet.diameterKm/12742).toStringAsFixed(2)}×',
            style:const TextStyle(fontSize:23,color:CosmoColors.amber,fontWeight:FontWeight.w900)),
        ]),
      ])),
      const SizedBox(height:12),
      const Text('*Moon counts are scientific catalog figures and can change as more are confirmed.',
        textAlign:TextAlign.center,style:TextStyle(color:CosmoColors.muted,fontSize:11)),
    ]);
  }
  String _suffix(int i)=>i==1?'st':i==2?'nd':i==3?'rd':'th';
}
class _Fact extends StatelessWidget {
  const _Fact({required this.icon,required this.label,required this.value});
  final IconData icon; final String label,value;
  @override Widget build(BuildContext context)=>GlassCard(padding:const EdgeInsets.all(12),child:Column(children:[
    Icon(icon,color:CosmoColors.cyan,size:20),const SizedBox(height:7),
    Text(label,style:const TextStyle(color:CosmoColors.muted,fontSize:11)),
    Text(value,maxLines:2,textAlign:TextAlign.center,
      style:const TextStyle(fontSize:12,fontWeight:FontWeight.bold)),
  ]));
}
