/// One curated, offline entry in the rotating Daily Space Discovery catalogue.
/// Descriptions are provided at Junior and Explorer reading levels.
class SpaceDiscovery {
  const SpaceDiscovery({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.juniorDescription,
    required this.explorerDescription,
    required this.funFact,
    required this.sourceUrl,
    this.planetName,
  });

  final String id;
  final String name;
  final String category;
  final String tagline;
  final String juniorDescription;
  final String explorerDescription;
  final String funFact;
  final String sourceUrl;
  final String? planetName;

  String descriptionFor(String mode) =>
      mode == 'explorer' ? explorerDescription : juniorDescription;
}
