import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/discovery_detail_view_model.dart';
import '../../auth/view_models/profile_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';
import 'space_discovery_art.dart';

class DiscoveryDetailScreen extends ConsumerWidget {
  const DiscoveryDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(discoveryDetailViewModelProvider(id));
    if (details == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Space object not found.'),
        TextButton(onPressed: () => context.go('/'), child: const Text('Return home')),
      ]));
    }
    final item = details.item;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 32), children: [
      Align(alignment: Alignment.centerLeft,
        child: IconButton(tooltip: 'Back to home', onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back))),
      Center(child: SpaceDiscoveryArt(item: item, size: 162)),
      const SizedBox(height: 12),
      Text(item.category.toUpperCase(), textAlign: TextAlign.center,
        style: const TextStyle(color: CosmoColors.cyan,
          fontSize: 11, letterSpacing: 1.7, fontWeight: FontWeight.w900)),
      const SizedBox(height: 7),
      Text(item.name, textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 6),
      Text(item.tagline, textAlign: TextAlign.center,
        style: const TextStyle(color: CosmoColors.muted, fontSize: 14)),
      const SizedBox(height: 19),
      ModeSwitch(mode: details.mode, onChanged: (newMode) async {
        try {
          await ref.read(profileViewModelProvider.notifier).changeMode(newMode);
        } catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save learning mode: $error')));
          }
        }
      }),
      const SizedBox(height: 14),
      GlassCard(child: Text(details.description,
        style: const TextStyle(fontSize: 16, height: 1.5))),
      const SizedBox(height: 12),
      GlassCard(child: Row(children: [
        const Icon(Icons.auto_awesome, color: CosmoColors.amber),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Did you know?', style: TextStyle(color: CosmoColors.amber,
            fontWeight: FontWeight.bold)),
          Text(item.funFact),
        ])),
      ])),
      if (item.planetName != null) ...[
        const SizedBox(height: 12),
        CosmoButton(label: 'Explore planet details',
          onPressed: () => context.go('/planet/${item.planetName}')),
      ],
      const SizedBox(height: 18),
      const Text('Curated astronomy reference · NASA Science',
        style: TextStyle(color: CosmoColors.muted, fontSize: 12)),
      const SizedBox(height: 4),
      SelectableText(item.sourceUrl,
        style: const TextStyle(color: CosmoColors.cyan, fontSize: 11)),
      const SizedBox(height: 8),
      const Text('Artwork is illustrative and not to scale.',
        style: TextStyle(color: CosmoColors.muted, fontSize: 11)),
    ]);
  }
}
