import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/planet.dart';

class PlanetViewState {
  const PlanetViewState({required this.planet,required this.mode});
  final PlanetInfo planet;
  final String mode;
}

final planetViewModelProvider=Provider.family<PlanetViewState,String>((ref,name)=>
  PlanetViewState(planet:ref.watch(planetCatalogRepositoryProvider).byName(name),
    mode:ref.watch(learningModeProvider)));
