import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/models/planet.dart';
import '../view_models/solar_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class SolarScreen extends ConsumerStatefulWidget {
  const SolarScreen({super.key});
  @override ConsumerState<SolarScreen> createState()=>_SolarScreenState();
}
class _SolarScreenState extends ConsumerState<SolarScreen> with SingleTickerProviderStateMixin {
  late final AnimationController orbit;
  @override void initState(){super.initState();orbit=AnimationController(vsync:this,duration:const Duration(seconds:40));orbit.repeat();}
  @override void dispose(){orbit.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final planetList=ref.watch(solarViewModelProvider);
    final reduced=MediaQuery.disableAnimationsOf(context);
    if(reduced&&orbit.isAnimating) orbit.stop();
    if(!reduced&&!orbit.isAnimating) orbit.repeat();
    return ListView(padding:const EdgeInsets.fromLTRB(18,12,18,32),children:[
      const CosmoHeader('Solar System',subtitle:'Tap a planet to discover its secrets'),
      const SizedBox(height:10),
      SizedBox(height:308,child:AnimatedBuilder(animation:orbit,builder:(context,_)=>CustomPaint(
        painter:_OrbitsPainter(phase:orbit.value*math.pi*2),child:Stack(children:[
          Center(child:GestureDetector(onTap:()=>_sunInfo(context),child:const PlanetOrb(name:'Sun',diameter:65))),
          for(var i=0;i<8;i++) _orbitingPlanet(context,i,orbit.value*math.pi*2,planetList),
        ])))),
      const SizedBox(height:14),
      Text('Explore all eight planets',style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:12),
      GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        itemCount:planetList.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount:4,crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:.79),
        itemBuilder:(ctx,i)=>GlassCard(padding:const EdgeInsets.all(5),onTap:()=>context.go('/planet/${planetList[i].name}'),
          child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            PlanetOrb(name:planetList[i].name,diameter:40),
            const SizedBox(height:6),Text(planetList[i].name,style:const TextStyle(fontSize:10,fontWeight:FontWeight.bold)),
          ]))),
      const SizedBox(height:12),
      const Text('Animated orbits are simplified for exploration; sizes, speeds and distances are not to scale.',
        style:TextStyle(color:CosmoColors.muted,fontSize:11),textAlign:TextAlign.center),
    ]);
  }
  Widget _orbitingPlanet(BuildContext context,int i,double phase,List<PlanetInfo> planetList){
    // Visual orbits within the fixed square view.
    final radii=<double>[50, 65, 83, 101, 119, 132, 140, 146];
    final a=phase/(.65+i*.3)+i*2.7;
    return Align(alignment:Alignment(math.cos(a)*radii[i]/154,math.sin(a)*radii[i]/154),
      child:GestureDetector(onTap:()=>context.go('/planet/${planetList[i].name}'),
        child:PlanetOrb(name:planetList[i].name,diameter:i==4||i==5?19:14)));
  }
  void _sunInfo(BuildContext context)=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
    title:const Text('Our Sun'),content:const Text('The Sun is the star at the centre of our Solar System. Its gravity holds the planets in orbit.'),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Close'))]));
}
class _OrbitsPainter extends CustomPainter {
  const _OrbitsPainter({required this.phase});
  final double phase;
  @override void paint(Canvas c,Size size){
    final center=Offset(size.width/2,size.height/2);
    final paint=Paint()..color=Colors.white.withValues(alpha:.14)
      ..style=PaintingStyle.stroke..strokeWidth=1;
    for (final r in <double>[50, 65, 83, 101, 119, 132, 140, 146]) {
      c.drawCircle(center,r,paint);
    }
    c.drawCircle(center,151,Paint()..color=CosmoColors.violet.withValues(alpha:.2)
      ..style=PaintingStyle.stroke..strokeWidth=1);
  }
  @override bool shouldRepaint(covariant _OrbitsPainter old)=>phase!=old.phase;
}
