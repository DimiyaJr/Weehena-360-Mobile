import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../utils/constants.dart';

/// Single bottom-nav tab: label, icons, and matching screen index.
class NavTab {
  const NavTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  NavigationDestination get destination => NavigationDestination(
        icon: Icon(icon),
        selectedIcon: Icon(selectedIcon),
        label: label,
      );
}

/// Builds a consistent 5-tab navigation bar for all roles.
class AppNavConfig {
  AppNavConfig({
    required this.tabs,
    required this.screens,
  });

  final List<NavTab> tabs;
  final List<Widget> screens;

  /// Standard layout: Home → Orders → Stock → Customers → Profile
  factory AppNavConfig.forRole(String role, List<Widget> screenBuilders) {
    final isSalesRep = role == UserRoles.salesRep;
    final stockLabel = isSalesRep ? 'My Stock' : 'Inventory';

    final tabDefs = [
      (label: 'Home', icon: Icons.home_outlined, selected: Icons.home),
      (label: 'Orders', icon: Icons.receipt_long_outlined, selected: Icons.receipt_long),
      (
        label: stockLabel,
        icon: Icons.inventory_2_outlined,
        selected: Icons.inventory_2,
      ),
      (label: 'Customers', icon: Icons.people_outline, selected: Icons.people),
      (label: 'Profile', icon: Icons.person_outline, selected: Icons.person),
    ];

    return AppNavConfig(
      tabs: tabDefs
          .map(
            (t) => NavTab(
              label: t.label,
              icon: t.icon,
              selectedIcon: t.selected,
            ),
          )
          .toList(),
      screens: screenBuilders,
    );
  }
}

/// Fixed 5-item bottom navigation with dark labels on white background.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  final List<NavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final index = currentIndex.clamp(0, tabs.length - 1);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: onTap,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: 64,
          indicatorColor: AppTheme.primary.withValues(alpha: 0.12),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: tabs.map((t) => t.destination).toList(),
        ),
      ),
    );
  }
}
