import 'package:flutter/material.dart';

const universePalette = <Color>[
  Color(0xff22d3ee), Color(0xffa78bfa), Color(0xfff472b6),
  Color(0xfffbbf24), Color(0xff34d399), Color(0xff60a5fa),
];

@immutable
class CustomPlanet {
  const CustomPlanet({required this.id, required this.name,
    required this.colorValue, required this.size, required this.orbitRadius,
    required this.orbitSpeed});
  final String id;
  final String name;
  final int colorValue;
  final double size; // normalized 0.5 to 1.6
  final double orbitRadius; // normalized 0.20 to 0.90
  final double orbitSpeed; // radians / second
  Color get color => Color(colorValue);
  CustomPlanet copyWith({String? name, int? colorValue, double? size,
    double? orbitRadius, double? orbitSpeed}) => CustomPlanet(
      id: id, name: name ?? this.name, colorValue: colorValue ?? this.colorValue,
      size: size ?? this.size, orbitRadius: orbitRadius ?? this.orbitRadius,
      orbitSpeed: orbitSpeed ?? this.orbitSpeed);

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'color': colorValue,
    'size': size, 'orbitRadius': orbitRadius, 'orbitSpeed': orbitSpeed};

  factory CustomPlanet.fromMap(Map<String, dynamic> m) => CustomPlanet(
    id: (m['id'] as String?) ?? '', name: (m['name'] as String?) ?? 'Planet',
    colorValue: (m['color'] as num?)?.toInt() ?? 0xff60a5fa,
    size: (m['size'] as num?)?.toDouble() ?? 1,
    orbitRadius: (m['orbitRadius'] as num?)?.toDouble() ?? .5,
    orbitSpeed: (m['orbitSpeed'] as num?)?.toDouble() ?? .5,
  );
}

@immutable
class Universe {
  const Universe({required this.id, required this.title, required this.planets,
    this.updatedAt});
  final String id;
  final String title;
  final List<CustomPlanet> planets;
  final DateTime? updatedAt;
  Universe copyWith({String? id, String? title, List<CustomPlanet>? planets,
    DateTime? updatedAt}) => Universe(id: id ?? this.id, title: title ?? this.title,
    planets: planets ?? this.planets, updatedAt: updatedAt ?? this.updatedAt);
  Map<String, dynamic> toMap() => {
    'title': title.trim(), 'star': 'Sun',
    'planets': planets.map((p) => p.toMap()).toList(),
  };
  factory Universe.fromMap(String id, Map<String, dynamic> m) {
    final raw = (m['planets'] as List?) ?? [];
    return Universe(id: id, title: (m['title'] as String?) ?? 'Untitled Universe',
      planets: raw.whereType<Map>().map((v) => CustomPlanet.fromMap(Map<String,dynamic>.from(v))).toList(),
      updatedAt: (m['updatedAt'] as dynamic)?.toDate() as DateTime?);
  }
}

String? validateUniverse(Universe u) {
  if (u.title.trim().isEmpty || u.title.length > 60) return 'Give your universe a name (1–60 characters).';
  if (u.planets.isEmpty || u.planets.length > 5) return 'Add between 1 and 5 planets.';
  if (u.planets.any((p) => p.id.isEmpty || p.id.length > 80)) return 'Invalid planet identifier.';
  if (u.planets.map((p)=>p.id).toSet().length!=u.planets.length) return 'Planet identifiers must be unique.';
  if (u.planets.any((p) => p.name.trim().isEmpty || p.name.length > 24)) return 'Planet names must be 1–24 characters.';
  if (u.planets.any((p) => !p.size.isFinite || !p.orbitRadius.isFinite || !p.orbitSpeed.isFinite || p.size < .5 || p.size > 1.6 || p.orbitRadius < .2 || p.orbitRadius > .9 || p.orbitSpeed <= 0 || p.orbitSpeed > 2)) return 'Planet settings are out of range.';
  return null;
}
