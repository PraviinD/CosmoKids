import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/universes_view_model.dart';
import '../../builder/view_models/builder_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class UniversesScreen extends ConsumerWidget {
  const UniversesScreen({super.key});
  @override Widget build(BuildContext context,WidgetRef ref){
    final page=ref.watch(universesPageViewModelProvider);
    final all=page.universes;
    return ListView(padding:const EdgeInsets.fromLTRB(18,14,18,30),children:[
      const CosmoHeader('My Universes',subtitle:'Your saved creations'),
      if(!page.signedIn) ...[
        const SizedBox(height:20),const GlassCard(child:Text('Sign in as an adult to save, revisit and edit your universes.')),
        const SizedBox(height:15),CosmoButton(label:'Adult Sign In',onPressed:()=>context.push('/sign-in')),
      ] else all.when(data:(items)=>Column(children:[
        if(items.isEmpty)const GlassCard(child:Text('You haven’t saved a universe yet. Try creating one!')),
        for(final u in items) Padding(padding:const EdgeInsets.only(bottom:11),child:GlassCard(
          padding:const EdgeInsets.all(12),child:Column(
            crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
            Container(width:70,height:64,decoration:BoxDecoration(color:const Color(0xff090923),borderRadius:BorderRadius.circular(16)),
              child:const Center(child:PlanetOrb(name:'Earth',diameter:38))),
            const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(u.title,maxLines:1,overflow:TextOverflow.ellipsis,
                style:const TextStyle(fontWeight:FontWeight.bold)),
              Text('${u.planets.length} planets · ${u.updatedAt?.toLocal().toString().split(' ').first??'Recently saved'}',
                maxLines:1,overflow:TextOverflow.ellipsis,
                style:const TextStyle(fontSize:11,color:CosmoColors.muted)),
            ])),
            PopupMenuButton<String>(onSelected:(action) async {
              if(action=='edit'){
                ref.read(builderViewModelProvider.notifier).load(u);
                context.go('/builder/${u.id}');
              } else if(action=='delete') {
                final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Delete universe?'),
                  content:Text('Delete ${u.title}? This cannot be undone.'),
                  actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
                    TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Delete'))]));
                if(yes==true) {try {await ref.read(universesViewModelProvider.notifier).delete(u.id);}
                  catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}}
              }
            },itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Open / Edit')),
              PopupMenuItem(value:'delete',child:Text('Delete'))]),
          ]),
            Align(alignment:Alignment.centerRight,child:TextButton.icon(
              onPressed:()=>context.go('/passport/${Uri.encodeComponent(u.id)}'),
              icon:const Icon(Icons.menu_book_rounded,size:18,color:CosmoColors.amber),
              label:const Text('View Passport'),
            )),
          ]))),
      ]),loading:()=>const Center(child:CircularProgressIndicator()),
        error:(e,_)=>GlassCard(child:Text('Unable to load universes: $e'))),
      const SizedBox(height:15),CosmoButton(label:'Create New Universe',icon:Icons.add,
        color:CosmoColors.cyan,onPressed:(){ref.read(builderViewModelProvider.notifier).reset();context.go('/builder');}),
    ]);
  }
}
