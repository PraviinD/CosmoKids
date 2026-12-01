import 'package:flutter/material.dart';

@immutable
class PlanetInfo {
  const PlanetInfo({required this.name, required this.kind, required this.diameterKm,
    required this.year, required this.descriptionJunior,
    required this.descriptionExplorer, required this.funFact,
    required this.colors, required this.order, required this.moons});
  final String name;
  final String kind;
  final int diameterKm;
  final String year;
  final int moons;
  final int order;
  final String descriptionJunior;
  final String descriptionExplorer;
  final String funFact;
  final List<Color> colors;
}

// Curated offline astronomy facts. Moon counts are a changing scientific catalog;
// this project focuses on stable sizes, year lengths and planetary classifications.
const planets = <PlanetInfo>[
  PlanetInfo(name: 'Mercury', kind: 'Rocky planet', diameterKm: 4879, year: '88 Earth days', moons: 0, order: 1,
    descriptionJunior: 'Mercury is the smallest planet and the closest to the Sun.',
    descriptionExplorer: 'Mercury is a small, heavily cratered rocky planet with an extremely thin exosphere.',
    funFact: 'A year on Mercury lasts only 88 Earth days.', colors: [Color(0xffe5e5e5), Color(0xff777777), Color(0xff474747)]),
  PlanetInfo(name: 'Venus', kind: 'Rocky planet', diameterKm: 12104, year: '225 Earth days', moons: 0, order: 2,
    descriptionJunior: 'Venus is our super-hot neighbour, covered by thick clouds.',
    descriptionExplorer: 'Venus has a dense carbon-dioxide atmosphere and extremely high surface pressure and temperature.',
    funFact: 'Venus is hotter at the surface than Mercury.', colors: [Color(0xffffefbb), Color(0xffe5ab51), Color(0xff87571e)]),
  PlanetInfo(name: 'Earth', kind: 'Rocky planet', diameterKm: 12742, year: '365 days', moons: 1, order: 3,
    descriptionJunior: 'Earth is our home, with oceans, air and living things.',
    descriptionExplorer: 'Earth has abundant liquid surface water, an atmosphere rich in nitrogen and oxygen, and a protective magnetic field.',
    funFact: 'Earth is the only planet known to support life.', colors: [Color(0xff60c1ff), Color(0xff2468cf), Color(0xff071e5c)]),
  PlanetInfo(name: 'Mars', kind: 'Rocky planet', diameterKm: 6779, year: '687 Earth days', moons: 2, order: 4,
    descriptionJunior: 'Mars is the rusty red planet. Robots explore its dusty surface.',
    descriptionExplorer: 'Mars has a thin carbon-dioxide atmosphere, polar ice caps and evidence of ancient flowing water.',
    funFact: 'Olympus Mons on Mars is the largest volcano in our Solar System.', colors: [Color(0xffffb087), Color(0xffc74a20), Color(0xff671f12)]),
  PlanetInfo(name: 'Jupiter', kind: 'Gas giant', diameterKm: 139820, year: '11.9 Earth years', moons: 95, order: 5,
    descriptionJunior: 'Jupiter is the biggest planet and has a huge swirling storm.',
    descriptionExplorer: 'Jupiter is a hydrogen-helium gas giant with powerful storms, a strong magnetic field and many moons.',
    funFact: 'The Great Red Spot is a giant storm.', colors: [Color(0xfff2dec2), Color(0xffc38b5c), Color(0xff955e39)]),
  PlanetInfo(name: 'Saturn', kind: 'Gas giant', diameterKm: 116460, year: '29.5 Earth years', moons: 146, order: 6,
    descriptionJunior: 'Saturn is famous for its spectacular rings made mostly of ice.',
    descriptionExplorer: 'Saturn is a low-density hydrogen-helium giant whose rings contain countless icy particles.',
    funFact: 'Saturn would float in water if you had a big enough ocean.', colors: [Color(0xffffeac0), Color(0xffd7b076), Color(0xff9b7045)]),
  PlanetInfo(name: 'Uranus', kind: 'Ice giant', diameterKm: 50724, year: '84 Earth years', moons: 28, order: 7,
    descriptionJunior: 'Uranus is an icy blue-green planet tipped on its side.',
    descriptionExplorer: 'Uranus is an ice giant with methane in its atmosphere and a rotation axis tilted about 98 degrees.',
    funFact: 'Uranus rotates almost on its side.', colors: [Color(0xffd8fbff), Color(0xff5cd2e6), Color(0xff277e99)]),
  PlanetInfo(name: 'Neptune', kind: 'Ice giant', diameterKm: 49244, year: '165 Earth years', moons: 16, order: 8,
    descriptionJunior: 'Neptune is a cold, windy blue world far from the Sun.',
    descriptionExplorer: 'Neptune is a remote ice giant with a methane-rich atmosphere and extremely strong winds.',
    funFact: 'Neptune takes about 165 Earth years to orbit the Sun.', colors: [Color(0xffa9c8ff), Color(0xff3b60ed), Color(0xff152479)]),
];

PlanetInfo getPlanet(String name) => planets.firstWhere(
  (p) => p.name.toLowerCase() == name.toLowerCase(),
  orElse: () => planets[2],
);
