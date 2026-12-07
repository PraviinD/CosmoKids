import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/universe.dart';
import '../../../data/repositories/providers.dart';

class BuilderCloudState {
  const BuilderCloudState({required this.ready, required this.signedIn});
  final bool ready;
  final bool signedIn;
}

final builderCloudStateProvider = Provider<BuilderCloudState>((ref) =>
    BuilderCloudState(
      ready: ref.watch(firebaseReadyProvider),
      signedIn: ref.watch(authStateProvider).value != null,
    ));

class BuilderViewModel extends Notifier<Universe> {
  @override Universe build() => const Universe(id:'',title:'My Universe',planets:[]);
  void reset() => state=const Universe(id:'',title:'My Universe',planets:[]);
  void load(Universe universe) => state=universe;
  void rename(String name) => state=state.copyWith(title:name);
  void addPlanet() {
    if (state.planets.length>=5) throw StateError('Maximum five planets per universe.');
    final i=state.planets.length;
    final planet=CustomPlanet(id:'p${DateTime.now().microsecondsSinceEpoch}_$i',
      name:'Planet ${i+1}', colorValue:universePalette[i%universePalette.length].toARGB32(),
      size:1,orbitRadius:(.23+i*.145).clamp(.2,.9),orbitSpeed:.7-i*.1);
    state=state.copyWith(planets:[...state.planets,planet]);
  }
  void modifyPlanet(String id,{String? name,int? colorValue,double? size,double? orbitRadius,double? orbitSpeed}) {
    state=state.copyWith(planets:state.planets.map((p) => p.id==id
      ? p.copyWith(name:name,colorValue:colorValue,size:size,orbitRadius:orbitRadius,orbitSpeed:orbitSpeed)
      : p).toList());
  }
  void removePlanet(String id) => state=state.copyWith(planets:state.planets.where((p)=>p.id!=id).toList());
  String? get validationError => validateUniverse(state);

  Future<Universe?> loadById(String id) async {
    final user=ref.read(authStateProvider).value;
    if(user==null) throw StateError('Sign in to open saved universes.');
    final universe=await ref.read(universeRepositoryProvider).get(user.uid,id);
    if(universe!=null) load(universe);
    return universe;
  }
  Future<String> saveToCloud(String title) async {
    rename(title);
    final error=validateUniverse(state);
    if(error!=null)throw ArgumentError(error);
    final user=ref.read(authStateProvider).value;
    if(user==null)throw StateError('Sign in to save universes.');
    final id=await ref.read(universeRepositoryProvider).save(user.uid,state);
    state=state.copyWith(id:id);
    return id;
  }

}
final builderViewModelProvider = NotifierProvider<BuilderViewModel,Universe>(BuilderViewModel.new);
