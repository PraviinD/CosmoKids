import '../../domain/models/planet.dart';
import '../services/planet_catalog_service.dart';

/// Repository boundary for bundled astronomy facts.
class PlanetCatalogRepository {
  const PlanetCatalogRepository(this.service);
  final PlanetCatalogService service;
  List<PlanetInfo> all() => service.all();
  PlanetInfo byName(String name) => service.byName(name);
}
