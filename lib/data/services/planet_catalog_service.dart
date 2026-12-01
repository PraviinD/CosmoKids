import '../../domain/models/planet.dart';

// Bundled astronomy data source. No internet connection is needed to explore.
class PlanetCatalogService {
  const PlanetCatalogService();
  List<PlanetInfo> all() => planets;
  PlanetInfo byName(String name) => getPlanet(name);
}
