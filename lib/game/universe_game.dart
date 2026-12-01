import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../domain/models/universe.dart';
import '../ui/core/widgets/planet_orb.dart';

// The independently learned Flame feature: an animated solar-system canvas.
// Planets have independent angular speeds, and changes in the Riverpod builder
// state are mirrored into this game by the host widget.
class UniverseGame extends FlameGame {
  UniverseGame({required this.planets,required this.running});
  List<CustomPlanet> planets;
  bool running;
  double phase=0;
  @override Color backgroundColor() => Colors.transparent;
  @override void update(double dt){
    super.update(dt);
    if(running) phase += dt;
  }
  @override void render(Canvas canvas){
    super.render(canvas);
    renderUniverse(canvas,Size(size.x,size.y),planets,phase);
  }
}

void renderUniverse(Canvas canvas,Size size,List<CustomPlanet> planets,double elapsed){
  final center=Offset(size.width/2,size.height/2);
  final radius=math.min(size.width,size.height)*.47;
  final orbitPaint=Paint()..color=Colors.white.withValues(alpha:.23)
    ..style=PaintingStyle.stroke..strokeWidth=1;
  for(final p in planets){
    canvas.drawCircle(center,p.orbitRadius*radius,orbitPaint);
  }
  final starRect=Rect.fromCircle(center:center,radius:radius*.2);
  canvas.drawCircle(center,radius*.22,Paint()..shader=RadialGradient(colors:[
    const Color(0xffffb703).withValues(alpha:.4),Colors.transparent,
  ]).createShader(Rect.fromCircle(center:center,radius:radius*.25)));
  canvas.drawCircle(center,radius*.17,Paint()..shader=const RadialGradient(
    colors:[Color(0xfffff6b0),Color(0xffffb703),Color(0xfffb5607)])
    .createShader(starRect));
  for(final p in planets){
    final angle=elapsed*p.orbitSpeed+(p.orbitRadius*6);
    final point=Offset(center.dx+math.cos(angle)*p.orbitRadius*radius,
      center.dy+math.sin(angle)*p.orbitRadius*radius);
    drawCustomPlanet(canvas,point,math.max(7,radius*.075*p.size),p.color);
  }
}
