import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../domain/models/space_discovery.dart';
import '../../core/widgets/planet_orb.dart';

/// Stylized code-drawn illustrations, not telescope photographs.
class SpaceDiscoveryArt extends StatelessWidget {
  const SpaceDiscoveryArt({super.key, required this.item, this.size = 110});
  final SpaceDiscovery item;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: item.planetName != null
            ? Center(child: PlanetOrb(name: item.planetName!, diameter: size * .87))
            : ClipRect(child: CustomPaint(painter: _DiscoveryPainter(item.category, item.id))),
      );
}

class _DiscoveryPainter extends CustomPainter {
  const _DiscoveryPainter(this.category, this.id);
  final String category;
  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centre = Offset(w / 2, h / 2);
    final r = math.min(w, h) * .34;
    final isComet = category == 'Comet';
    final isGalaxy = category == 'Galaxy' || category == 'Star cluster';
    final isCloud = category == 'Nebula' || category == 'Supernova remnant';
    final isStar = category == 'Star';
    final isBlackHole = category == 'Black hole';
    final isRock = category == 'Moon' || category == 'Dwarf planet' || category == 'Asteroid';

    // Reproducible stars and a soft glow make the artwork legible on gradients.
    final sparkle = Paint()..color = Colors.white.withValues(alpha: .72);
    for (var i = 0; i < 12; i++) {
      final a = i * 2.399;
      final d = .27 + (i % 5) * .12;
      canvas.drawCircle(
        Offset(centre.dx + math.cos(a) * w * d, centre.dy + math.sin(a) * h * d),
        i % 4 == 0 ? 1.7 : .85, sparkle,
      );
    }
    if (isComet) {
      final tail = Paint()
        ..shader = LinearGradient(colors: [Colors.cyanAccent.withValues(alpha: .05),
          Colors.white.withValues(alpha: .85)]).createShader(Rect.fromLTWH(8, 8, w - 16, h - 16))
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        canvas.drawLine(Offset(w * .09, h * (.12 + i * .17)),
          Offset(w * .67, h * (.52 + i * .035)), tail..strokeWidth = 3.2 + i);
      }
      canvas.drawCircle(Offset(w * .69, h * .57), r * .48,
        Paint()..shader = const RadialGradient(colors: [Colors.white, Color(0xff8cd7fb),
          Color(0xff3956cc)]).createShader(Rect.fromCircle(center: Offset(w * .69, h * .57), radius: r * .48)));
      return;
    }
    if (isGalaxy) {
      canvas.drawOval(Rect.fromCenter(center: centre, width: w * .93, height: h * .54),
        Paint()..color = const Color(0xffbd88ff).withValues(alpha: .24));
      for (var arm = 0; arm < 4; arm++) {
        final p = Paint()
          ..color = (arm.isEven ? const Color(0xffb8e4ff) : const Color(0xffffd4f7)).withValues(alpha: .8)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(Rect.fromCenter(center: centre,
            width: w * (.40 + arm * .16), height: h * (.24 + arm * .09)),
            arm * 1.18, math.pi * 1.36, false, p);
      }
      canvas.drawCircle(centre, r * .22,
        Paint()..color = const Color(0xffffefc2));
      return;
    }
    if (isCloud) {
      final palette = id == 'orion-nebula'
          ? [const Color(0xffd35feb), const Color(0xff59c6ed)]
          : [const Color(0xffff886c), const Color(0xff7166fa)];
      for (var i = 0; i < 13; i++) {
        final a = i * 2.35;
        final pos = centre + Offset(math.cos(a) * r * .75, math.sin(a) * r * .68);
        canvas.drawCircle(pos, r * (.49 + (i % 4) * .07),
          Paint()..color = palette[i % 2].withValues(alpha: .21));
      }
      canvas.drawCircle(centre, r * .24,
        Paint()..color = Colors.white.withValues(alpha: .9));
      return;
    }
    if (isBlackHole) {
      canvas.save();
      canvas.translate(centre.dx, centre.dy);
      canvas.rotate(-.42);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w * .88, height: h * .43),
        Paint()..color = const Color(0xffffa451).withValues(alpha: .84));
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w * .63, height: h * .31),
        Paint()..color = const Color(0xfffcdfa4));
      canvas.drawCircle(Offset.zero, r * .91, Paint()..color = const Color(0xff090815));
      canvas.restore();
      return;
    }
    if (isStar) {
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5;
        canvas.drawLine(
          centre + Offset(math.cos(a) * r * .76, math.sin(a) * r * .76),
          centre + Offset(math.cos(a) * r * 1.38, math.sin(a) * r * 1.38),
          Paint()..color = const Color(0xffffe4a7).withValues(alpha: .72)
            ..strokeWidth = 2.5..strokeCap = StrokeCap.round,
        );
      }
    }
    if (isRock || isStar) {
      final first = isStar ? const Color(0xfffff3bd)
          : category == 'Moon' ? const Color(0xffe8e9ff)
          : const Color(0xffd7bb98);
      final middle = isStar ? const Color(0xffffba37)
          : category == 'Moon' ? const Color(0xffa5a9c9)
          : const Color(0xff9b775e);
      canvas.drawCircle(centre, r,
        Paint()..shader = RadialGradient(center: const Alignment(-.4, -.5),
          colors: [first, middle, const Color(0xff242041)])
          .createShader(Rect.fromCircle(center: centre, radius: r)));
      if (isRock) {
        final crater = Paint()..color = const Color(0xff44415f).withValues(alpha: .24);
        canvas.drawCircle(centre + Offset(-r * .24, -r * .19), r * .23, crater);
        canvas.drawCircle(centre + Offset(r * .39, r * .17), r * .14, crater);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DiscoveryPainter old) =>
      category != old.category || id != old.id;
}
