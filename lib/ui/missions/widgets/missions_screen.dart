import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/missions_view_model.dart';
import '../../auth/view_models/profile_view_model.dart';
import '../../../domain/models/mission.dart';
import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final practice = ref.watch(missionsViewModelProvider);
    final vm = ref.read(missionsViewModelProvider.notifier);
    final signedIn = ref.watch(missionSignedInProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
      children: [
        CosmoHeader('Space Missions',
          subtitle: !signedIn ? 'Practice mode · Sign in for points' : 'Earn verified space points',
          trailing: IconButton(
            tooltip: 'Leaderboard',
            onPressed: () => context.go('/leaderboard'),
            icon: const Icon(Icons.emoji_events),
          ),
        ),
        ModeSwitch(mode: practice.mode, onChanged: (m) async {
          try {
            await ref.read(profileViewModelProvider.notifier).changeMode(m);
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not save learning mode: $error')));
            }
          }
        }),
        const SizedBox(height: 10),
        GlassCard(onTap:()=>context.go('/questions'),child:const Row(children:[
          Icon(Icons.psychology_alt_outlined,color:CosmoColors.cyan),
          SizedBox(width:10),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Discovery Questions',style:TextStyle(fontWeight:FontWeight.bold)),
            Text('Easy → medium → hard · offline practice',
              style:TextStyle(fontSize:11,color:CosmoColors.muted)),
          ])),Icon(Icons.chevron_right),
        ])),
        const SizedBox(height: 12),
        Wrap(spacing: 7, children: [
          for (final m in MissionKind.values)
            ChoiceChip(
              label: Text(switch (m) {
                MissionKind.order => 'Planet Order',
                MissionKind.match => 'Match',
                MissionKind.orbit => 'Orbit',
              }),
              selected: practice.kind == m,
              onSelected: (_) => vm.switchKind(m),
            ),
        ]),
        const SizedBox(height: 14),
        GlassCard(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.rocket_launch, color: CosmoColors.amber),
              const SizedBox(width: 8),
              Expanded(child: Text(practice.mission.title, style: Theme.of(context).textTheme.titleLarge)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Text(
                practice.kind == MissionKind.order
                    ? 'Planet order challenge'
                    : '${practice.questionCount} questions in this level',
                style: const TextStyle(color: CosmoColors.cyan, fontSize: 11),
              )),
              TextButton.icon(
                onPressed: practice.submitting ? null : vm.nextQuestion,
                icon: const Icon(Icons.shuffle, size: 17),
                label: Text(practice.kind == MissionKind.order ? 'Shuffle' : 'New Question'),
              ),
            ]),
            const SizedBox(height: 8),
            Text(practice.mission.prompt, style: const TextStyle(color: CosmoColors.muted)),
            const SizedBox(height: 18),
            if (practice.kind == MissionKind.order) ...[
              const Text('Drag the grip ≡ or use the arrow buttons to reorder:',
                style: TextStyle(fontSize: 12, color: CosmoColors.cyan)),
              const SizedBox(height: 8),
              ReorderableListView(
                key: ValueKey('order-${practice.mode}-${practice.mission.id}'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: vm.reorder,
                children: [
                  for (var i = 0; i < practice.ordered.length; i++)
                    Container(
                      key: ValueKey(practice.ordered[i]),
                      margin: const EdgeInsets.only(bottom: 7),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(children: [
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.all(7),
                            child: Icon(Icons.drag_indicator, color: CosmoColors.cyan, size: 24),
                          ),
                        ),
                        PlanetOrb(name: practice.ordered[i], diameter: 27),
                        const SizedBox(width: 7),
                        Expanded(child: Text(practice.ordered[i],
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                        IconButton(
                          tooltip: 'Move ${practice.ordered[i]} up',
                          visualDensity: VisualDensity.compact,
                          iconSize: 18,
                          onPressed: i == 0 ? null : () => vm.movePlanet(i, i - 1),
                          icon: const Icon(Icons.keyboard_arrow_up),
                        ),
                        IconButton(
                          tooltip: 'Move ${practice.ordered[i]} down',
                          visualDensity: VisualDensity.compact,
                          iconSize: 18,
                          onPressed: i == practice.ordered.length - 1 ? null : () => vm.movePlanet(i, i + 1),
                          icon: const Icon(Icons.keyboard_arrow_down),
                        ),
                      ]),
                    ),
                ],
              ),
            ] else ...[
              if (practice.kind == MissionKind.orbit) ...[
                const Text('Drag the spacecraft onto the correct planetary orbit (or tap a planet):',
                  style: TextStyle(fontSize:12,color:CosmoColors.cyan)),
                const SizedBox(height:10),
                Center(child:Draggable<String>(
                  data:'spacecraft',
                  feedback:const Material(color:Colors.transparent,
                    child:Icon(Icons.rocket_launch,color:CosmoColors.amber,size:44)),
                  childWhenDragging:const Icon(Icons.rocket_launch_outlined,
                    color:CosmoColors.muted,size:34),
                  child:const Icon(Icons.rocket_launch,color:CosmoColors.amber,size:42),
                )),
                const SizedBox(height:12),
              ],
              const Text('Select your answer:',
                style: TextStyle(fontSize: 12, color: CosmoColors.cyan)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.55,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                children: [
                  for (final option in practice.choices)
                    GlassCard(
                      padding: const EdgeInsets.all(7),
                      borderColor: option == practice.selected ? CosmoColors.amber : null,
                      onTap: () => vm.select(option),
                      child: DragTarget<String>(
                        onWillAcceptWithDetails:(details)=>practice.kind==MissionKind.orbit && details.data=='spacecraft',
                        onAcceptWithDetails: (_) => vm.select(option),
                        builder:(context,candidates,rejected)=>Column(
                          mainAxisAlignment:MainAxisAlignment.center,
                          children:[
                            Container(
                              padding:const EdgeInsets.all(3),
                              decoration:BoxDecoration(shape:BoxShape.circle,
                                border:Border.all(color:candidates.isNotEmpty
                                  ? CosmoColors.amber : CosmoColors.cyan.withValues(alpha:.25))),
                              child:PlanetOrb(name:option,diameter:40)),
                            Text(option,style:const TextStyle(fontSize:12,fontWeight:FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              Chip(label: Text('${practice.mode == 'junior' ? 'Junior' : 'Explorer'} · +${practice.mission.points} points')),
              const Spacer(),
              const Icon(Icons.shield_outlined, color: CosmoColors.cyan, size: 18),
              const Text('Server verified',
                style: TextStyle(fontSize: 11, color: CosmoColors.muted)),
            ]),
            if (practice.status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(practice.status, style: const TextStyle(
                  color: CosmoColors.amber, fontWeight: FontWeight.w600)),
              ),
            SizedBox(width: double.infinity,
              child: CosmoButton(
                label: practice.submitting ? 'Checking…' : 'Check Answer',
                icon: Icons.check_rounded,
                onPressed: practice.submitting ? null : vm.check,
              ),
            ),
          ],
        )),
        const SizedBox(height: 10),
        const Text('Practice questions change each time. Ranked points are awarded once per mission and level.',
          style: TextStyle(color: CosmoColors.muted, fontSize: 11),
          textAlign: TextAlign.center),
      ],
    );
  }
}
