import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/providers.dart';
import '../../../domain/models/space_discovery.dart';

class DiscoveryDetailState {
  const DiscoveryDetailState({required this.item, required this.mode});
  final SpaceDiscovery item;
  final String mode;
  String get description => item.descriptionFor(mode);
}

final discoveryDetailViewModelProvider =
    Provider.family<DiscoveryDetailState?, String>((ref, id) {
  final item = ref.watch(spaceDiscoveryRepositoryProvider).byId(id);
  if (item == null) return null;
  return DiscoveryDetailState(item: item, mode: ref.watch(learningModeProvider));
});
