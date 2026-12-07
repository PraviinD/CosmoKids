import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/providers.dart';
import '../../../domain/models/universe.dart';

/// Read-only presentation data for one saved, fictional solar system.
/// It is derived from the existing Universe model; no new Firestore fields.
class PassportPlanet {
  const PassportPlanet({
    required this.name,
    required this.colorValue,
    required this.relativeSize,
    required this.orbitDistance,
    required this.orbDiameter,
  });

  final String name;
  final int colorValue;
  final String relativeSize;
  final String orbitDistance;
  final double orbDiameter;
}

class UniversePassportData {
  const UniversePassportData({
    required this.title,
    required this.starName,
    required this.planetCount,
    required this.lastUpdated,
    required this.planets,
  });

  final String title;
  final String starName;
  final int planetCount;
  final String lastUpdated;
  final List<PassportPlanet> planets;

  factory UniversePassportData.fromUniverse(Universe universe) {
    final date = universe.updatedAt?.toLocal();
    final updated = date == null
        ? 'Saved space creation'
        : 'Updated ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return UniversePassportData(
      title: universe.title,
      starName: 'Sun', // Universe.toMap() currently stores this star.
      planetCount: universe.planets.length,
      lastUpdated: updated,
      planets: [
        for (final planet in universe.planets)
          PassportPlanet(
            name: planet.name,
            colorValue: planet.colorValue,
            relativeSize: '${planet.size.toStringAsFixed(2)}×',
            orbitDistance: '${(planet.orbitRadius * 100).round()}%',
            orbDiameter: 26.0 + planet.size.clamp(0.5, 1.6).toDouble() * 22.0,
          ),
      ],
    );
  }
}

/// Screen state exposes sign-in status without importing data providers in the UI.
class UniversePassportPageState {
  const UniversePassportPageState({required this.signedIn, this.passport});

  final bool signedIn;
  final UniversePassportData? passport;
}

/// The screen knows only this ViewModel; it never calls Firestore directly.
/// The existing repository enforces user ownership via the saved path.
final universePassportViewModelProvider =
    FutureProvider.autoDispose.family<UniversePassportPageState, String>(
  (ref, universeId) async {
    final user = await ref.watch(authStateProvider.future);
    if (user == null) {
      return const UniversePassportPageState(signedIn: false);
    }
    if (universeId.isEmpty) {
      return const UniversePassportPageState(signedIn: true);
    }
    final universe = await ref.watch(universeRepositoryProvider).get(
      user.uid,
      universeId,
    );
    return UniversePassportPageState(
      signedIn: true,
      passport: universe == null ? null : UniversePassportData.fromUniverse(universe),
    );
  },
);
