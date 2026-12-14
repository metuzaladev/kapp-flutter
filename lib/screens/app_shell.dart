import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/bottom_nav.dart';

/// The frame around the four tabs: the current screen with the bottom navigation on top.
///
/// The active tab follows the path: everything under /map belongs to "Kaart" and so on.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final current = AppTab.values.firstWhere((tab) => location.startsWith(tab.path), orElse: () => AppTab.home);
    return Scaffold(
      // The screen continues under the floating navigation bar, like in Figma.
      extendBody: true,
      body: child,
      bottomNavigationBar: KappBottomNav(current: current, onSelect: (tab) => context.go(tab.path)),
    );
  }
}
