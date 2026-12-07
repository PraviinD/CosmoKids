import 'package:flutter_test/flutter_test.dart';
import 'package:cosmokids/domain/models/universe.dart';
import 'package:cosmokids/ui/universes/view_models/universe_passport_view_model.dart';

void main() {
  test('passport summarizes an existing universe without changing its data', () {
    final universe = Universe(
      id: 'saved-1',
      title: 'Starlight Garden',
      updatedAt: DateTime(2026, 12, 7),
      planets: const [
        CustomPlanet(
          id: 'a', name: 'Nova', colorValue: 0xff22d3ee,
          size: 1.2, orbitRadius: 0.45, orbitSpeed: 0.7,
        ),
        CustomPlanet(
          id: 'b', name: 'Echo', colorValue: 0xfffbbf24,
          size: 0.8, orbitRadius: 0.62, orbitSpeed: 0.5,
        ),
      ],
    );

    final passport = UniversePassportData.fromUniverse(universe);
    expect(passport.title, 'Starlight Garden');
    expect(passport.starName, 'Sun');
    expect(passport.planetCount, 2);
    expect(passport.lastUpdated, 'Updated 2026-12-07');
    expect(passport.planets.map((p) => p.name).toList(), ['Nova', 'Echo']);
    expect(passport.planets.first.relativeSize, '1.20×');
    expect(passport.planets.first.orbitDistance, '45%');
    expect(universe.planets.first.name, 'Nova');
  });

  test('passport safely handles an unsaved empty universe for presentation', () {
    const universe = Universe(id: '', title: 'My Universe', planets: []);
    final passport = UniversePassportData.fromUniverse(universe);
    expect(passport.planetCount, 0);
    expect(passport.planets, isEmpty);
    expect(passport.lastUpdated, 'Saved space creation');
  });

  test('passport visual planet sizes stay within the artwork area', () {
    const universe = Universe(id: 'x', title: 'Orbits', planets: [
      CustomPlanet(id: 'a', name: 'Tiny', colorValue: 0xff000000,
        size: 0.5, orbitRadius: 0.2, orbitSpeed: 1.0),
      CustomPlanet(id: 'b', name: 'Large', colorValue: 0xffffffff,
        size: 1.6, orbitRadius: 0.9, orbitSpeed: 1.0),
    ]);
    final passport = UniversePassportData.fromUniverse(universe);
    expect(passport.planets.first.orbDiameter, greaterThan(0));
    expect(passport.planets.last.orbDiameter, lessThanOrEqualTo(65));
  });
}
