import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../view_models/missions_view_model.dart';
import '../../../domain/models/mission.dart';
import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class MissionsScreen extends ConsumerStatefulWidget {
  const MissionsScreen({super.key});

  @override
  ConsumerState<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends ConsumerState<MissionsScreen> {
  final Random _random = Random();
  final Map<String, String> _previousQuestions = {};
  MissionKind kind = MissionKind.order;
  String mode = 'junior';
  late Mission mission;
  List<String> ordered = [];
  List<String> choices = [];
  String? selected;
  bool submitting = false;
  String status = '';

  @override
  void initState() {
    super.initState();
    _prepareQuestion();
  }

  void _prepareQuestion() {
    final bank = ref.read(missionsViewModelProvider.notifier).questionsFor(kind, mode);
    final key = '${kind.name}-$mode';
    final previous = _previousQuestions[key];
    final candidates = bank.where((m) => m.id != previous).toList();
    final available = candidates.isNotEmpty ? candidates : bank;
    mission = available[_random.nextInt(available.length)];
    _previousQuestions[key] = mission.id;
    ordered = List<String>.of(mission.answers);
    choices = List<String>.of(mission.answers)..shuffle(_random);
    // The ordering exercise should start in a mixed-up order.
    if (kind == MissionKind.order) {
      ordered.shuffle(_random);
      if (ordered.join('|') == mission.correct.join('|') && ordered.length > 1) {
        final first = ordered.removeAt(0);
        ordered.add(first);
      }
    }
    selected = null;
    status = '';
  }

  void _switch(MissionKind next, String newMode) {
    setState(() {
      kind = next;
      mode = newMode;
      _prepareQuestion();
    });
  }

  void _nextQuestion() {
    if (submitting) return;
    setState(_prepareQuestion);
  }

  void _movePlanet(int fromIndex, int toIndex) {
    if (toIndex < 0 || toIndex >= ordered.length || fromIndex == toIndex) return;
    setState(() {
      final planet = ordered.removeAt(fromIndex);
      ordered.insert(toIndex, planet);
      status = '';
    });
  }

  Future<void> _check() async {
    final currentMission = mission;
    final answer = kind == MissionKind.order ? List<String>.of(ordered) : <String>[?selected];
    if (answer.length != currentMission.correct.length) {
      setState(() => status = 'Select an answer first.');
      return;
    }
    if (!ref.read(missionsViewModelProvider.notifier).checkAnswer(currentMission, answer)) {
      setState(() => status = 'Not quite! Review the planet facts and try again.');
      return;
    }
    final signedIn = ref.read(missionSignedInProvider);
    if (!signedIn) {
      setState(() => status = 'Correct! Great exploring! Sign in to earn ranked points.');
      return;
    }
    setState(() => submitting = true);
    try {
      final result = await ref.read(missionsViewModelProvider.notifier)
          .submit(kind, mode, currentMission.id, answer);
      if (mounted) {
        setState(() => status = result.alreadyCompleted
            ? 'Correct! You already earned points for this mission and level.'
            : 'Correct! You earned ${result.earned} verified points!');
      }
    } catch (error) {
      if (mounted) {
        setState(() => status = 'Your answer is correct, but points could not be recorded: $error');
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        ModeSwitch(mode: mode, onChanged: (m) {
          ref.read(missionsViewModelProvider.notifier).setLearningMode(m);
          _switch(kind, m);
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
              selected: kind == m,
              onSelected: (_) => _switch(m, mode),
            ),
        ]),
        const SizedBox(height: 14),
        GlassCard(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(Icons.rocket_launch, color: CosmoColors.amber),
              const SizedBox(width: 8),
              Expanded(child: Text(mission.title, style: Theme.of(context).textTheme.titleLarge)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Text(
                kind == MissionKind.order
                    ? 'Planet order challenge'
                    : '${ref.read(missionsViewModelProvider.notifier).questionsFor(kind, mode).length} questions in this level',
                style: const TextStyle(color: CosmoColors.cyan, fontSize: 11),
              )),
              TextButton.icon(
                onPressed: submitting ? null : _nextQuestion,
                icon: const Icon(Icons.shuffle, size: 17),
                label: Text(kind == MissionKind.order ? 'Shuffle' : 'New Question'),
              ),
            ]),
            const SizedBox(height: 8),
            Text(mission.prompt, style: const TextStyle(color: CosmoColors.muted)),
            const SizedBox(height: 18),
            if (kind == MissionKind.order) ...[
              const Text('Drag the grip ≡ or use the arrow buttons to reorder:',
                style: TextStyle(fontSize: 12, color: CosmoColors.cyan)),
              const SizedBox(height: 8),
              ReorderableListView(
                key: ValueKey('order-$mode-${mission.id}'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (oldIndex, newIndex) => _movePlanet(oldIndex, newIndex),
                children: [
                  for (var i = 0; i < ordered.length; i++)
                    Container(
                      key: ValueKey(ordered[i]),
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
                        PlanetOrb(name: ordered[i], diameter: 27),
                        const SizedBox(width: 7),
                        Expanded(child: Text(ordered[i],
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                        IconButton(
                          tooltip: 'Move ${ordered[i]} up',
                          visualDensity: VisualDensity.compact,
                          iconSize: 18,
                          onPressed: i == 0 ? null : () => _movePlanet(i, i - 1),
                          icon: const Icon(Icons.keyboard_arrow_up),
                        ),
                        IconButton(
                          tooltip: 'Move ${ordered[i]} down',
                          visualDensity: VisualDensity.compact,
                          iconSize: 18,
                          onPressed: i == ordered.length - 1 ? null : () => _movePlanet(i, i + 1),
                          icon: const Icon(Icons.keyboard_arrow_down),
                        ),
                      ]),
                    ),
                ],
              ),
            ] else ...[
              if (kind == MissionKind.orbit) ...[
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
                  for (final option in choices)
                    GlassCard(
                      padding: const EdgeInsets.all(7),
                      borderColor: option == selected ? CosmoColors.amber : null,
                      onTap: () => setState(() { selected = option; status = ''; }),
                      child: DragTarget<String>(
                        onWillAcceptWithDetails:(details)=>kind==MissionKind.orbit && details.data=='spacecraft',
                        onAcceptWithDetails:(_)=>setState(() {selected=option;status='';}),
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
              Chip(label: Text('${mode == 'junior' ? 'Junior' : 'Explorer'} · +${mission.points} points')),
              const Spacer(),
              const Icon(Icons.shield_outlined, color: CosmoColors.cyan, size: 18),
              const Text('Server verified',
                style: TextStyle(fontSize: 11, color: CosmoColors.muted)),
            ]),
            if (status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(status, style: const TextStyle(
                  color: CosmoColors.amber, fontWeight: FontWeight.w600)),
              ),
            SizedBox(width: double.infinity,
              child: CosmoButton(
                label: submitting ? 'Checking…' : 'Check Answer',
                icon: Icons.check_rounded,
                onPressed: submitting ? null : _check,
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
