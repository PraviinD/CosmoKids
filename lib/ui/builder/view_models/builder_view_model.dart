import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/universe.dart';
import '../../../data/repositories/providers.dart';

class BuilderCloudState {
  const BuilderCloudState({required this.ready, required this.userId});
  final bool ready;
  final String? userId;
  bool get signedIn => userId != null;
}

final builderCloudStateProvider = Provider<BuilderCloudState>((ref) =>
    BuilderCloudState(
      ready: ref.watch(firebaseReadyProvider),
      userId: ref.watch(signedInUidProvider),
    ));

class BuilderViewModel extends Notifier<Universe> {
  static const _empty = Universe(id: '', title: 'My Universe', planets: []);
  int _draftVersion = 0;

  @override
  Universe build() {
    ref.listen<String?>(signedInUidProvider, (previous, next) {
      // A visitor may sign in to save their draft. An owner's draft is private.
      if (previous != null && previous != next) reset();
    });
    return _empty;
  }

  void reset() {
    _draftVersion++;
    state = _empty;
  }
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
    final requestRef = ref;
    final uid = requestRef.read(signedInUidProvider);
    if (uid == null) throw StateError('Sign in to open saved universes.');
    final version = ++_draftVersion;
    final universe = await requestRef.read(universeRepositoryProvider).get(uid, id);
    if (!requestRef.mounted || version != _draftVersion ||
        requestRef.read(signedInUidProvider) != uid) {
      return null;
    }
    if (universe != null) state = universe;
    return universe;
  }
  Future<String?> saveToCloud(String title) async {
    rename(title);
    final error=validateUniverse(state);
    if(error!=null)throw ArgumentError(error);
    final requestRef = ref;
    final uid = requestRef.read(signedInUidProvider);
    if (uid == null) throw StateError('Sign in to save universes.');
    final version = _draftVersion;
    final id = await requestRef.read(universeRepositoryProvider).save(uid, state);
    if (!requestRef.mounted || version != _draftVersion ||
        requestRef.read(signedInUidProvider) != uid) {
      return null;
    }
    state=state.copyWith(id:id);
    return id;
  }

}
final builderViewModelProvider = NotifierProvider<BuilderViewModel,Universe>(BuilderViewModel.new);
