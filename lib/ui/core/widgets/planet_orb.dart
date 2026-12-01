import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../domain/models/planet.dart';

class PlanetOrb extends StatelessWidget {
  const PlanetOrb({required this.name,required this.diameter,super.key});
  final String name;
  final double diameter;
  @override Widget build(BuildContext context) => Semantics(label:'$name planet',image:true,
    child:CustomPaint(size:Size(diameter*1.55,diameter*1.25),
      painter:PlanetPainter(name: name)));
}

class PlanetPainter extends CustomPainter {
  PlanetPainter({required this.name});
  final String name;
  @override void paint(Canvas canvas,Size size){
    final planet=getPlanet(name);
    final isSun=name=='Sun';
    final bodyDiameter=math.min(size.width/1.55,size.height/1.25);
    final c=Offset(size.width/2,size.height/2);
    final r=bodyDiameter/2;
    final rect=Rect.fromCircle(center:c,radius:r);
    if(name=='Saturn'||name=='Uranus') _ring(canvas,c,r,back:true);
    if(name=='Sun'){
      canvas.drawCircle(c,r*1.42,Paint()..shader=RadialGradient(colors:[const Color(0xffffad21).withValues(alpha:.35),Colors.transparent])
        .createShader(Rect.fromCircle(center:c,radius:r*1.42)));
    }
    canvas.drawCircle(c,r,Paint()..shader=RadialGradient(center:const Alignment(-.4,-.5),radius:1.2,
      colors:isSun ? const [Color(0xfffff6b0),Color(0xffffb703),Color(0xfffb5607)] : planet.colors).createShader(rect));
    canvas.save();canvas.clipPath(Path()..addOval(rect));
    if(name=='Earth'){
      final green=Paint()..color=const Color(0xff39b979).withValues(alpha:.86);
      canvas.drawOval(Rect.fromCenter(center:Offset(c.dx-r*.35,c.dy-r*.3),width:r*.72,height:r*.9),green);
      canvas.drawOval(Rect.fromCenter(center:Offset(c.dx+r*.32,c.dy+r*.36),width:r*.6,height:r*.75),green);
      canvas.drawOval(Rect.fromCenter(center:Offset(c.dx-r*.27,c.dy+r*.57),width:r*.58,height:r*.32),Paint()..color=const Color(0xffd4a56b));
      canvas.drawArc(Rect.fromCenter(center:c,width:r*1.6,height:r*.9),.1,2.5,false,Paint()..color=Colors.white.withValues(alpha:.27)..style=PaintingStyle.stroke..strokeWidth=r*.08);
    }
    if(name=='Jupiter'||name=='Saturn'){
      final cs=name=='Jupiter'? [const Color(0xffa25f3d),const Color(0xfff2d5b3),const Color(0xffc58b60)]
          : [const Color(0xffb48b52),const Color(0xffedd6a5),const Color(0xffc69b65)];
      for(var i=0;i<6;i++){
        final y=c.dy-r+(i+.5)*r/3;
        canvas.drawRect(Rect.fromLTWH(c.dx-r,y,2*r,r*.17),Paint()..color=cs[i%3].withValues(alpha:.5));
      }
      if(name=='Jupiter') canvas.drawOval(Rect.fromCenter(center:Offset(c.dx+r*.25,c.dy+r*.2),width:r*.52,height:r*.2),Paint()..color=const Color(0xff9e442a));
    }
    if(name=='Mercury'||name=='Mars'){
      final dark=Paint()..color=Colors.black.withValues(alpha:.17);
      for(final p in [const Offset(-.35,.22),const Offset(.3,-.38),const Offset(.2,.4)]){
        canvas.drawCircle(Offset(c.dx+p.dx*r,c.dy+p.dy*r),r*.15,dark);
      }
    }
    // Spherical highlight and night side
    if (name != 'Sun') {
      canvas.drawCircle(c,r,Paint()..shader=RadialGradient(
        center:const Alignment(.65,.65),radius:1.0,colors:[Colors.transparent,Colors.black.withValues(alpha:.70)])
          .createShader(rect));
    }
    canvas.restore();
    canvas.drawCircle(c,r,Paint()..color=Colors.white.withValues(alpha:.14)
      ..style=PaintingStyle.stroke..strokeWidth=1);
    if(name=='Saturn'||name=='Uranus') _ring(canvas,c,r,back:false);
  }
  void _ring(Canvas canvas,Offset c,double r,{required bool back}){
    canvas.save();canvas.translate(c.dx,c.dy);
    canvas.rotate(name=='Saturn' ? -.3 : 1.27);
    if(!back){
      // lower/front half visually crosses the planetary disc
      canvas.drawArc(Rect.fromCenter(center:Offset.zero,width:r*3,height:r*.78),0,math.pi,false,
        Paint()..color=(name=='Saturn'?const Color(0xfff7d99f):const Color(0xff9eeefa))
          .withValues(alpha:.82)..style=PaintingStyle.stroke..strokeWidth=math.max(2,r*.16));
    } else {
      for(final k in [1.08,1.25,1.42]){
        canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:r*2*k,height:r*.72*k),
          Paint()..color=const Color(0xffecd7a8).withValues(alpha:.32)
            ..style=PaintingStyle.stroke..strokeWidth=math.max(1,r*.10));
      }
    }
    canvas.restore();
  }
  @override bool shouldRepaint(covariant PlanetPainter old)=>name!=old.name;
}

// Custom-planet colors, including a highlight to make them look spherical.
void drawCustomPlanet(Canvas c,Offset center,double radius,Color color){
  final rect=Rect.fromCircle(center:center,radius:radius);
  c.drawCircle(center,radius,Paint()..shader=RadialGradient(
    center:const Alignment(-.45,-.5),radius:1.2,
    colors:[Color.lerp(color,Colors.white,.50)!,color,Color.lerp(color,Colors.black,.77)!]).createShader(rect));
  c.drawCircle(center,radius,Paint()..color=Colors.white.withValues(alpha:.20)
    ..style=PaintingStyle.stroke..strokeWidth=1);
}
