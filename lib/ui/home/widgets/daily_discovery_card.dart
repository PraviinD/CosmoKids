import 'package:flutter/material.dart';
import '../../../domain/models/space_discovery.dart';
import 'space_discovery_art.dart';

/// Responsive: intrinsic content height, flexible text and separate artwork.
/// No absolutely-positioned button or planet can cover the call to action.
class DailyDiscoveryCard extends StatelessWidget {
  const DailyDiscoveryCard({super.key, required this.item, required this.onDiscover});
  final SpaceDiscovery item;
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 325;
      final artworkSize = compact ? 84.0 : 112.0;
      return ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Container(
          constraints: const BoxConstraints(minHeight: 202),
          decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff5930c6), Color(0xffb43bba), Color(0xffb95a63)],
          )),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(flex: compact ? 8 : 7, child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DAILY SPACE DISCOVERY · ${item.category.toUpperCase()}',
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800,
                      letterSpacing: 1, color: Color(0xffffeedb))),
                  const SizedBox(height: 8),
                  Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white,
                      fontSize: compact ? 22 : 26, height: 1.04,
                      fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  Text(item.tagline, maxLines: 3, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.28)),
                  const SizedBox(height: 13),
                  FilledButton(
                    onPressed: onDiscover,
                    style: FilledButton.styleFrom(backgroundColor: Colors.white,
                      foregroundColor: const Color(0xff582ac2),
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                      minimumSize: const Size(0, 37),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: const Text('Discover more',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                  ),
                ],
              )),
              const SizedBox(width: 6),
              SizedBox(width: artworkSize, child: Center(
                child: SpaceDiscoveryArt(item: item, size: artworkSize),
              )),
            ]),
          ),
        ),
      );
    });
  }
}
