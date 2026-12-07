import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/cosmo_theme.dart';
import '../view_models/universe_passport_view_model.dart';

/// Optional Universe Passport: a read-only keepsake for an existing saved universe.
/// Everything is already stored with the Universe; no additional writes or rules.
class UniversePassportScreen extends ConsumerWidget {
  const UniversePassportScreen({super.key, required this.universeId});

  final String universeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(universePassportViewModelProvider(universeId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            tooltip: 'Back to My Universes',
            onPressed: () => context.go('/universes'),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        const CosmoHeader(
          'Universe Passport',
          subtitle: 'A keepsake for your own space creation',
        ),
        const SizedBox(height: 8),
        details.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Column(
            children: [
              GlassCard(child: Text('Unable to load passport: $error')),
              const SizedBox(height: 12),
              CosmoButton(
                label: 'Return to My Universes',
                onPressed: () => context.go('/universes'),
              ),
            ],
          ),
          data: (page) {
            final passport = page.passport;
            if (passport == null) {
              return Column(
                children: [
                  GlassCard(
                    child: Text(page.signedIn
                        ? 'This saved universe could not be found.'
                        : 'Sign in as an adult to view your saved universe passports.'),
                  ),
                  const SizedBox(height: 12),
                  CosmoButton(
                    label: page.signedIn ? 'My Universes' : 'Adult Sign In',
                    onPressed: () => page.signedIn
                        ? context.go('/universes')
                        : context.push('/sign-in'),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PassportCover(passport: passport),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.public_rounded, color: CosmoColors.cyan),
                    const SizedBox(width: 9),
                    Text('Planet roster',
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 12),
                for (var index = 0; index < passport.planets.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PassportPlanetRow(
                      planet: passport.planets[index],
                      index: index + 1,
                    ),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'This is a fictional universe you designed in CosmoKids. '
                  'Planet sizes, colours and orbits are illustrative, not to scale.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: CosmoColors.muted),
                ),
                const SizedBox(height: 18),
                CosmoButton(
                  label: 'Return to My Universes',
                  icon: Icons.collections_bookmark_rounded,
                  onPressed: () => context.go('/universes'),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PassportCover extends StatelessWidget {
  const _PassportCover({required this.passport});
  final UniversePassportData passport;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff45317e), Color(0xff251b5a), Color(0xff102b42)],
        ),
        border: Border.all(color: CosmoColors.amber.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  size: 18, color: CosmoColors.amber),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'COSMOKIDS · UNIVERSE PASSPORT',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w900,
                    color: CosmoColors.amber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Divider(color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 13),
          Text(
            passport.title,
            style: Theme.of(context).textTheme.headlineMedium,
            softWrap: true,
          ),
          const SizedBox(height: 6),
          Text(passport.lastUpdated,
              style: const TextStyle(
                  color: CosmoColors.muted, fontSize: 12)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _PassportChip(
                icon: Icons.wb_sunny_rounded,
                label: 'Star: ${passport.starName}',
                accent: CosmoColors.amber,
              ),
              _PassportChip(
                icon: Icons.public_rounded,
                label: '${passport.planetCount} ${passport.planetCount == 1 ? 'planet' : 'planets'}',
                accent: CosmoColors.cyan,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PassportChip extends StatelessWidget {
  const _PassportChip({
    required this.icon,
    required this.label,
    required this.accent,
  });
  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: accent, size: 17),
            const SizedBox(width: 7),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _PassportPlanetRow extends StatelessWidget {
  const _PassportPlanetRow({required this.planet, required this.index});
  final PassportPlanet planet;
  final int index;

  @override
  Widget build(BuildContext context) {
    final planetColor = Color(planet.colorValue);
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SizedBox(
            width: 65,
            height: 65,
            child: Center(
              child: Container(
                width: planet.orbDiameter,
                height: planet.orbDiameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.45, -0.5),
                    colors: [
                      Colors.white.withValues(alpha: 0.85),
                      planetColor,
                      planetColor.withValues(alpha: 0.50),
                    ],
                    stops: const [0.0, 0.38, 1.0],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(planet.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 5),
                Text('Relative size ${planet.relativeSize}',
                    style: const TextStyle(
                        fontSize: 12, color: CosmoColors.muted)),
                Text('Orbit setting ${planet.orbitDistance}',
                    style: const TextStyle(
                        fontSize: 12, color: CosmoColors.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(index.toString().padLeft(2, '0'),
              style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: CosmoColors.amber)),
        ],
      ),
    );
  }
}
