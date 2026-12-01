import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';

class CosmoColors {
  static const bg=Color(0xff090821);
  static const panel=Color(0xff17133d);
  static const violet=Color(0xff8b5cf6);
  static const fuchsia=Color(0xffd946ef);
  static const cyan=Color(0xff22d3ee);
  static const amber=Color(0xfffbbf24);
  static const emerald=Color(0xff10b981);
  static const muted=Color(0xffada9cd);
}
final cosmoTheme=ThemeData(
  useMaterial3:true,
  brightness:Brightness.dark,
  colorScheme:ColorScheme.fromSeed(seedColor:CosmoColors.violet,brightness:Brightness.dark),
  scaffoldBackgroundColor:CosmoColors.bg,
  appBarTheme:const AppBarTheme(backgroundColor:Colors.transparent),
  inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white.withValues(alpha:.08),
    border:OutlineInputBorder(borderRadius:BorderRadius.circular(18)),
    enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:BorderSide(color:Colors.white.withValues(alpha:.15)))),
  textTheme:const TextTheme(headlineLarge:TextStyle(fontWeight:FontWeight.w900,letterSpacing:-.7),
    headlineMedium:TextStyle(fontWeight:FontWeight.w800),
    titleLarge:TextStyle(fontWeight:FontWeight.w800),
    titleMedium:TextStyle(fontWeight:FontWeight.w700)),
);

class GlassCard extends StatelessWidget {
  const GlassCard({required this.child,super.key,this.padding=const EdgeInsets.all(16),this.onTap,this.borderColor});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  @override Widget build(BuildContext context) => ClipRRect(borderRadius:BorderRadius.circular(24),child:BackdropFilter(
    filter:ImageFilter.blur(sigmaX:10,sigmaY:10),
    child:Material(color:Colors.transparent,child:Ink(
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(24),
        gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
          colors:[Colors.white.withValues(alpha:.14),Colors.white.withValues(alpha:.045)]),
        border:Border.all(color:borderColor??Colors.white.withValues(alpha:.15))),
      child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(24),child:Padding(padding:padding,child:child))))));
}

class CosmoButton extends StatelessWidget {
  const CosmoButton({required this.label,required this.onPressed,super.key,this.icon,this.primary=true,this.color});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final Color? color;
  @override Widget build(BuildContext context) => Opacity(opacity:onPressed == null ? 0.55 : 1.0,child:Material(
    borderRadius:BorderRadius.circular(25),color:Colors.transparent,
    child:Ink(
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),
      gradient:primary ? LinearGradient(colors:[color??CosmoColors.violet, color==null?CosmoColors.fuchsia:color!.withValues(alpha:.75)])
        : LinearGradient(colors:[Colors.white.withValues(alpha:.12),Colors.white.withValues(alpha:.05)]),
      border:primary?null:Border.all(color:Colors.white.withValues(alpha:.25))),
      child:InkWell(onTap:onPressed,borderRadius:BorderRadius.circular(25),child:Padding(
        padding:const EdgeInsets.symmetric(horizontal:17,vertical:13),
        child:Row(mainAxisAlignment:MainAxisAlignment.center,mainAxisSize:MainAxisSize.min,children:[
          if(icon!=null)...[Icon(icon,size:18),const SizedBox(width:7)],
          Flexible(child:Text(label,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800))),
        ]))))));
}

class SpaceBackground extends StatelessWidget {
  const SpaceBackground({required this.child,super.key});
  final Widget child;
  @override Widget build(BuildContext context) => Stack(children:[
    const Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:RadialGradient(
      center:Alignment(-.55,-.95),radius:1.4,colors:[Color(0xff302069),Color(0xff111033),CosmoColors.bg])))),
    const Positioned.fill(child:CustomPaint(painter:StarsPainter())),
    SafeArea(child:child),
  ]);
}
class StarsPainter extends CustomPainter {
  const StarsPainter();
  @override void paint(Canvas c,Size size){
    final random=math.Random(4768);
    for(var i=0;i<135;i++){
      final x=random.nextDouble()*size.width;
      final y=random.nextDouble()*size.height;
      final r=random.nextDouble()<.10?1.3:.5;
      c.drawCircle(Offset(x,y),r,Paint()..color=Colors.white.withValues(alpha:.24+random.nextDouble()*.60));
    }
    c.drawCircle(Offset(size.width*.92,size.height*.13),size.width*.22,
      Paint()..shader=RadialGradient(colors:[CosmoColors.violet.withValues(alpha:.12),Colors.transparent])
        .createShader(Rect.fromCircle(center:Offset(size.width*.92,size.height*.13),radius:size.width*.22)));
  }
  @override bool shouldRepaint(covariant StarsPainter old)=>false;
}
class CosmoHeader extends StatelessWidget {
  const CosmoHeader(this.title,{super.key,this.subtitle,this.trailing});
  final String title;final String? subtitle;final Widget? trailing;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:Theme.of(context).textTheme.headlineMedium),
      if(subtitle!=null) Text(subtitle!,style:const TextStyle(color:CosmoColors.muted,fontSize:13)),
    ])),?trailing,
  ]));
}
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({super.key,required this.mode,required this.onChanged});
  final String mode;final ValueChanged<String> onChanged;
  @override Widget build(BuildContext context)=>GlassCard(padding:const EdgeInsets.all(5),child:Row(children:[
    for(final name in ['junior','explorer']) Expanded(child:Padding(padding:const EdgeInsets.all(2),child:CosmoButton(
      label:name=='junior'?'Junior':'Explorer',primary:mode==name,
      onPressed:()=>onChanged(name)))),
  ]));
}
