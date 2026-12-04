import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/planet.dart';

final solarViewModelProvider=Provider<List<PlanetInfo>>((ref)=>
  ref.watch(planetCatalogRepositoryProvider).all());
