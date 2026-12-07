import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../ui/core/widgets/cosmo_theme.dart';
import '../ui/home/widgets/home_screen.dart';
import '../ui/home/widgets/discovery_detail_screen.dart';
import '../ui/explore/widgets/solar_screen.dart';
import '../ui/explore/widgets/planet_screen.dart';
import '../ui/builder/widgets/builder_screen.dart';
import '../ui/universes/widgets/universes_screen.dart';
import '../ui/universes/widgets/universe_passport_screen.dart';
import '../ui/auth/widgets/sign_in_screen.dart';
import '../ui/auth/widgets/profile_screen.dart';
import '../ui/missions/widgets/missions_screen.dart';
import '../ui/leaderboard/widgets/leaderboard_screen.dart';
import '../ui/questions/widgets/solar_questions_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router=GoRouter(initialLocation:'/',routes:[
    ShellRoute(builder:(context,state,child)=>CosmoShell(path:state.uri.path,child:child),routes:[
      GoRoute(path:'/',builder:(_,_)=>const HomeScreen()),
      GoRoute(path:'/discovery/:id',builder:(_,s)=>DiscoveryDetailScreen(id:s.pathParameters['id']??'')),
      GoRoute(path:'/solar',builder:(_,_)=>const SolarScreen()),
      GoRoute(path:'/planet/:name',builder:(_,s)=>PlanetScreen(name:s.pathParameters['name']??'Earth')),
      GoRoute(path:'/builder',builder:(_,_)=>const BuilderScreen()),
      GoRoute(path:'/builder/:id',builder:(_,s)=>BuilderScreen(universeId:s.pathParameters['id'])),
      GoRoute(path:'/universes',builder:(_,_)=>const UniversesScreen()),
      GoRoute(path:'/passport/:id',builder:(_,s)=>UniversePassportScreen(universeId:s.pathParameters['id']??'')),
      GoRoute(path:'/missions',builder:(_,_)=>const MissionsScreen()),
      GoRoute(path:'/questions',builder:(_,_)=>const SolarQuestionsScreen()),
      GoRoute(path:'/leaderboard',builder:(_,_)=>const LeaderboardScreen()),
      GoRoute(path:'/profile',builder:(_,_)=>const ProfileScreen()),
    ]),
    GoRoute(path:'/sign-in',builder:(_,_)=>const SignInScreen()),
  ]);
  ref.onDispose(router.dispose);
  return router;
});

class CosmoShell extends StatelessWidget {
  const CosmoShell({super.key,required this.path,required this.child});
  final String path;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final index = (path == '/' || path.startsWith('/discovery')) ? 0
      : (path.startsWith('/solar') || path.startsWith('/planet')) ? 1
      : (path.startsWith('/builder') || path.startsWith('/universes') || path.startsWith('/passport')) ? 2
      : (path.startsWith('/missions') || path.startsWith('/leaderboard') || path.startsWith('/questions')) ? 3 : 4;
    const routes = ['/', '/solar', '/builder', '/missions', '/profile'];
    return Scaffold(
      body: SpaceBackground(child: child),
      bottomNavigationBar: NavigationBar(
        height: 70,
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(routes[i]),
        backgroundColor: const Color(0xff10102f),
        indicatorColor: CosmoColors.violet.withValues(alpha: .38),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Build'),
          NavigationDestination(icon: Icon(Icons.rocket_launch), label: 'Missions'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
