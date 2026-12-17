import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/context_l10n.dart';
import '../ui/adaptive.dart';

class NavigationShellScaffold extends StatelessWidget {
  const NavigationShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final destinations = [
      _Destination(
        label: context.l10n.navStart,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
      ),
      _Destination(label: context.l10n.navSearch, icon: Icons.search),
      _Destination(
        label: context.l10n.navTours,
        icon: Icons.book_outlined,
        selectedIcon: Icons.book,
      ),
      _Destination(
        label: context.l10n.navStatistics,
        icon: Icons.bar_chart_outlined,
        selectedIcon: Icons.bar_chart,
      ),
      _Destination(
        label: context.l10n.navProfile,
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // iPhone and iPad keep the tab bar like native iOS apps; Mac and others use a rail.
        if (constraints.maxWidth >= 700 &&
            defaultTargetPlatform != TargetPlatform.iOS) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  extended: constraints.maxWidth >= 1000,
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _goToBranch,
                  labelType: constraints.maxWidth >= 1000
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: [
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(
                          destination.selectedIcon ?? destination.icon,
                        ),
                        label: Text(destination.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        if (defaultTargetPlatform == TargetPlatform.iOS) {
          // iPhone and iPad: floating glass tab bar, content scrolls underneath.
          return Scaffold(
            extendBody: true,
            body: navigationShell,
            bottomNavigationBar: GlassTabBar(
              currentIndex: navigationShell.currentIndex,
              onTap: _goToBranch,
              items: [
                for (final d in destinations)
                  (
                    icon: d.icon,
                    activeIcon: d.selectedIcon ?? d.icon,
                    label: d.label,
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _goToBranch,
            destinations: [
              for (final destination in destinations)
                NavigationDestination(
                  label: destination.label,
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(
                    destination.selectedIcon ?? destination.icon,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _goToBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}
