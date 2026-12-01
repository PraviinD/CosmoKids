import 'package:flutter_test/flutter_test.dart';
import 'package:cosmokids/domain/models/universe.dart';

void main(){
  const one=CustomPlanet(id:'1',name:'Aqua',colorValue:0xff22d3ee,size:1,orbitRadius:.4,orbitSpeed:.7);
  test('a valid universe passes validation',(){
    final u=Universe(id:'',title:'My Universe',planets:[one]);
    expect(validateUniverse(u),isNull);
  });
  test('more than five planets are rejected',(){
    final u=Universe(id:'',title:'Too many',planets:List.generate(6,(i)=>one.copyWith(name:'World $i')));
    expect(validateUniverse(u),contains('5'));
  });
  test('planets are serializable and editable',(){
    final edited=one.copyWith(name:'New Planet',size:1.4);
    final restored=CustomPlanet.fromMap(edited.toMap());
    expect(restored.name,'New Planet');
    expect(restored.size,1.4);
    expect(restored.orbitRadius,.4);
  });
  test('invalid planet size is rejected',(){
    final u=Universe(id:'',title:'Bad size',planets:[one.copyWith(size:4)]);
    expect(validateUniverse(u),isNotNull);
  });
}
