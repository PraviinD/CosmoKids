import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/repositories/providers.dart';
import 'routing/router.dart';
import 'ui/core/widgets/cosmo_theme.dart';

class CosmoKidsApp extends ConsumerWidget {
  const CosmoKidsApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(profileProvider,(previous,next){
      final saved=next.value?.mode;
      if(saved!=null && ref.read(learningModeProvider)!=saved){
        ref.read(learningModeProvider.notifier).set(saved);
      }
    });
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'CosmoKids',
      theme: cosmoTheme,
      routerConfig: router,
    );
  }
}
