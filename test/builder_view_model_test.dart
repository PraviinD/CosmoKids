import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cosmokids/ui/builder/view_models/builder_view_model.dart';

void main(){
  test('builder adds planets and enforces the five planet limit',(){
    final container=ProviderContainer();
    addTearDown(container.dispose);
    final vm=container.read(builderViewModelProvider.notifier);
    for (var i=0;i<5;i++) {
      vm.addPlanet();
    }
    expect(container.read(builderViewModelProvider).planets.length,5);
    expect(()=>vm.addPlanet(),throwsStateError);
  });
  test('builder can modify a planet without replacing others',(){
    final container=ProviderContainer();
    addTearDown(container.dispose);
    final vm=container.read(builderViewModelProvider.notifier);
    vm.addPlanet();vm.addPlanet();
    final original=container.read(builderViewModelProvider).planets;
    vm.modifyPlanet(original.first.id,name:'Starlight');
    final changed=container.read(builderViewModelProvider).planets;
    expect(changed.first.name,'Starlight');
    expect(changed.last.name,original.last.name);
  });
  test('builder can rename, reset, and reject unsaved empty universes',(){
    final container=ProviderContainer();
    addTearDown(container.dispose);
    final vm=container.read(builderViewModelProvider.notifier);
    vm.rename('Cosmic Garden');
    expect(container.read(builderViewModelProvider).title,'Cosmic Garden');
    expect(vm.validationError,isNotNull);
    vm.addPlanet();
    expect(vm.validationError,isNull);
    vm.reset();
    expect(container.read(builderViewModelProvider).planets,isEmpty);
  });
}
