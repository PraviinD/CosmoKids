import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/models/universe.dart';
import '../../../game/universe_game.dart';
import '../view_models/builder_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';

class BuilderScreen extends ConsumerWidget {
  const BuilderScreen({this.universeId, super.key});
  final String? universeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(builderCloudStateProvider.select((cloud) => cloud.userId));
    return _BuilderEditor(key: ValueKey((uid, universeId)), universeId: universeId);
  }
}

class _BuilderEditor extends ConsumerStatefulWidget {
  const _BuilderEditor({required super.key, required this.universeId});
  final String? universeId;
  @override ConsumerState<_BuilderEditor> createState()=>_BuilderScreenState();
}
class _BuilderScreenState extends ConsumerState<_BuilderEditor> {
  late final UniverseGame game;
  late final TextEditingController title;
  bool playing=true,saving=false,loading=false;
  String? selectedId;
  String? renamingPlanetId;
  String planetNameDraft = '';
  @override void initState(){
    super.initState();
    game=UniverseGame(planets:[],running:true);
    title=TextEditingController(text:ref.read(builderViewModelProvider).title);
    if(widget.universeId!=null) {
      loading=true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load(widget.universeId!);
      });
    }
  }
  Future<void> _load(String id) async {
    if (!ref.read(builderCloudStateProvider).signedIn) {
      if (mounted) setState(() => loading = false);
      return;
    }
    try {
      final universe=await ref.read(builderViewModelProvider.notifier).loadById(id);
      if(universe!=null && mounted){
        setState(()=>selectedId=universe.planets.isNotEmpty?universe.planets.first.id:null);
      }
    } catch(e) {if(mounted) _message('$e');}
    finally {if(mounted) setState(()=>loading=false);}
  }
  @override void dispose(){game.pauseEngine();title.dispose();super.dispose();}
  void _message(String message){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));}
  Future<void> _save() async {
    final vm=ref.read(builderViewModelProvider.notifier);
    vm.rename(title.text);
    final validation=vm.validationError;
    if(validation!=null){_message(validation);return;}
    final cloud = ref.read(builderCloudStateProvider);
    if (!cloud.ready) {
      _message('Cloud saving needs Firebase setup. You can continue exploring offline.');
      return;
    }
    if (!cloud.signedIn) {
      _message('Sign in as an adult to save your creation.');
      // Keep the current draft on this page. The adult can sign in from Profile.
      return;
    }
    setState(()=>saving=true);
    try {
      final id = await vm.saveToCloud(title.text);
      if(mounted && id != null) _message('Universe saved!');
    } catch(e){if(mounted) _message('Could not save: $e');}
    finally{if(mounted)setState(()=>saving=false);}
  }
  // Edit names directly in the builder. Avoid an animated dialog with a
  // TextEditingController that could be disposed before its exit completes.
  void _beginPlanetRename(CustomPlanet planet) {
    setState(() {
      renamingPlanetId = planet.id;
      planetNameDraft = planet.name;
    });
  }
  void _commitPlanetRename(CustomPlanet planet) {
    final newName = planetNameDraft.trim();
    if (newName.isEmpty || newName.length > 24) {
      _message('Planet name must contain 1–24 characters.');
      return;
    }
    // Remove the editing TextField before notifying Riverpod consumers.
    setState(() => renamingPlanetId = null);
    ref.read(builderViewModelProvider.notifier)
        .modifyPlanet(planet.id, name: newName);
  }
  @override Widget build(BuildContext context){
    ref.listen(builderViewModelProvider.select((draft) => draft.title), (_, next) {
      if (title.text != next) title.text = next;
    });
    final u=ref.watch(builderViewModelProvider);
    final cloud=ref.watch(builderCloudStateProvider);
    game.planets=u.planets;
    game.running=playing&&!MediaQuery.disableAnimationsOf(context);
    final p=u.planets.where((p)=>p.id==selectedId).firstOrNull;
    return ListView(padding:const EdgeInsets.fromLTRB(18,12,18,34),children:[
      CosmoHeader('Universe Builder',subtitle:'Create up to five unique orbiting planets',trailing:IconButton(
        tooltip:'My Universes',onPressed:()=>context.go('/universes'),icon:const Icon(Icons.collections_bookmark_rounded))),
      if(loading)const LinearProgressIndicator(),
      const SizedBox(height:8),
      TextField(controller:title,maxLength:60,
        onChanged: ref.read(builderViewModelProvider.notifier).rename,
        decoration:const InputDecoration(
        labelText:'Universe name',prefixIcon:Icon(Icons.auto_awesome))),
      const SizedBox(height:5),
      GlassCard(padding:const EdgeInsets.all(8),child:AspectRatio(aspectRatio:1.15,child:ClipRRect(
        borderRadius:BorderRadius.circular(18),child:GameWidget(game:game)))),
      const SizedBox(height:12),
      Text('${u.planets.length}/5 planets · Select one below to customize',
        style:const TextStyle(fontSize:12,color:CosmoColors.muted)),const SizedBox(height:7),
      SizedBox(height:54,child:ListView(scrollDirection:Axis.horizontal,children:[
        for(final planet in u.planets) Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(
          selected:selectedId==planet.id,label:Text(planet.name),
          onSelected:(_)=>setState(() {selectedId=planet.id;renamingPlanetId=null;}))),
      ])),
      if(p!=null) GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[CircleAvatar(backgroundColor:p.color,radius:13),const SizedBox(width:12),
          if (renamingPlanetId == p.id) ...[
            Expanded(child:TextFormField(
              key:ValueKey('planet-rename-${p.id}'),
              initialValue:p.name,
              autofocus:true,
              maxLength:24,
              decoration:const InputDecoration(
                labelText:'Planet name',counterText:'',
                contentPadding:EdgeInsets.symmetric(horizontal:12,vertical:9)),
              onChanged:(value)=>planetNameDraft=value,
              onFieldSubmitted:(_)=>_commitPlanetRename(p),
            )),
            IconButton(tooltip:'Save planet name',
              onPressed:()=>_commitPlanetRename(p),
              icon:const Icon(Icons.check_rounded)),
            IconButton(tooltip:'Cancel rename',
              onPressed:()=>setState(()=>renamingPlanetId=null),
              icon:const Icon(Icons.close_rounded)),
          ] else ...[
            Expanded(child:Text(p.name,style:const TextStyle(fontWeight:FontWeight.w800))),
            IconButton(tooltip:'Rename planet',
              onPressed:()=>_beginPlanetRename(p),
              icon:const Icon(Icons.edit_outlined)),
            IconButton(tooltip:'Remove planet',onPressed:(){
              ref.read(builderViewModelProvider.notifier).removePlanet(p.id);
              setState(() {selectedId=null;renamingPlanetId=null;});
            },icon:const Icon(Icons.delete_outline)),
          ],
        ]),
        const SizedBox(height:8),
        const Text('Planet colour'),Wrap(spacing:8,children:[for(final color in universePalette)
          GestureDetector(onTap:()=>ref.read(builderViewModelProvider.notifier).modifyPlanet(p.id,colorValue:color.toARGB32()),
            child:Container(margin:const EdgeInsets.symmetric(vertical:6),height:29,width:29,
              decoration:BoxDecoration(shape:BoxShape.circle,color:color,border:Border.all(
                color:p.colorValue==color.toARGB32()?Colors.white:Colors.transparent,width:3)))),
        ]),
        _adjust('Size',p.size,.5,1.6,(v)=>ref.read(builderViewModelProvider.notifier).modifyPlanet(p.id,size:v)),
        _adjust('Orbit distance',p.orbitRadius,.2,.9,(v)=>ref.read(builderViewModelProvider.notifier).modifyPlanet(p.id,orbitRadius:v)),
        _adjust('Orbit speed',p.orbitSpeed,.1,2,(v)=>ref.read(builderViewModelProvider.notifier).modifyPlanet(p.id,orbitSpeed:v)),
      ])),
      const SizedBox(height:16),
      Row(children:[Expanded(child:CosmoButton(label:'Add Planet',icon:Icons.add,color:CosmoColors.emerald,onPressed:u.planets.length>=5?null:(){
        ref.read(builderViewModelProvider.notifier).addPlanet();
        final created=ref.read(builderViewModelProvider).planets.last;
        setState(() {selectedId=created.id;renamingPlanetId=null;});
      })),const SizedBox(width:8),
      Expanded(child:CosmoButton(label:playing?'Pause':'Play',icon:playing?Icons.pause:Icons.play_arrow,
        onPressed:()=>setState(()=>playing=!playing))),
      ]),const SizedBox(height:8),
      CosmoButton(label:saving?'Saving…':'Save Universe',icon:Icons.save_alt,color:Colors.blue,
        onPressed:saving?null:_save),
      const SizedBox(height:10),
      if (!cloud.ready)
        const Padding(
          padding:EdgeInsets.only(bottom:8),
          child:Text('Visitor mode: configure Firebase and sign in to save universes.',
            textAlign:TextAlign.center,
            style:TextStyle(fontSize:12,color:CosmoColors.amber)),
        ),
      const Text('Fictional planets and circular orbits are simplified—not a physics simulation.',
        style:TextStyle(fontSize:11,color:CosmoColors.muted),textAlign:TextAlign.center),
    ]);
  }
  Widget _adjust(String label,double v,double min,double max,ValueChanged<double> onChanged)=>Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('$label · ${v.toStringAsFixed(2)}',style:const TextStyle(fontSize:12)),
      Slider(value:v.clamp(min,max),min:min,max:max,onChanged:onChanged),
    ]);
}
