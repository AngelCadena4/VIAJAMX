import 'package:flutter/material.dart';
import '../models/models.dart';
import 'home_screen.dart';
import 'explore_screen.dart';
import 'destination_screen.dart';
import 'planner_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import '../widgets/ui.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  String initialCategory = 'Todos';
  String? planDestination;
  int planRevision = 0, exploreRevision = 0;
  void openExplore([String category = 'Todos']) {
    setState(() {
      initialCategory = category;
      exploreRevision++;
      index = 1;
    });
  }

  void openPlanner([String? id]) {
    setState(() {
      planDestination = id;
      planRevision++;
      index = 2;
    });
  }

  void openDetail(Destination d, [String? tag]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (ctx) => DestinationScreen(
              destination: d,
              heroTag: tag,
              onPlan: () {
                Navigator.of(ctx).pop();
                openPlanner(d.id);
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onExplore: openExplore,
        onDetail: openDetail,
        onPlan: openPlanner,
        onProfile: () => setState(() => index = 4),
      ),
      ExploreScreen(
        key: ValueKey(exploreRevision),
        initialCategory: initialCategory,
        onDetail: openDetail,
      ),
      PlannerScreen(
        key: ValueKey(planRevision),
        initialDestination: planDestination,
      ),
      FavoritesScreen(onDetail: openDetail, onExplore: openExplore),
      const ProfileScreen(),
    ];
    final nav = [
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded, color: teal),
        label: 'Inicio',
      ),
      const NavigationDestination(
        icon: Icon(Icons.explore_outlined),
        selectedIcon: Icon(Icons.explore_rounded, color: teal),
        label: 'Explorar',
      ),
      const NavigationDestination(
        icon: Icon(Icons.luggage_outlined),
        selectedIcon: Icon(Icons.luggage_rounded, color: teal),
        label: 'Viajes',
      ),
      const NavigationDestination(
        icon: Icon(Icons.favorite_border_rounded),
        selectedIcon: Icon(Icons.favorite, color: teal),
        label: 'Favoritos',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person_rounded, color: teal),
        label: 'Perfil',
      ),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: index, children: screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: nav,
      ),
    );
  }
}
