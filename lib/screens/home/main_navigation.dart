import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/offline_banner.dart';
import '../customers/customers_list_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../inventory/inventory_list_screen.dart';
import '../inventory/sales_rep_inventory_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../security/security_check_incomplete_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  AppNavConfig? _navConfig;

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().user?.role ?? '';

    if (role == UserRoles.securityGuard) {
      return const SecurityCheckIncompleteScreen();
    }

    final isSalesRep = role == UserRoles.salesRep;

    _navConfig = AppNavConfig.forRole(
      role,
      [
        const DashboardScreen(),
        const OrdersScreen(),
        isSalesRep
            ? const SalesRepInventoryScreen()
            : const InventoryListScreen(),
        const CustomersListScreen(),
        const ProfileScreen(),
      ],
    );

    final navIndex = _index.clamp(0, _navConfig!.screens.length - 1);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: IndexedStack(
              index: navIndex,
              children: _navConfig!.screens,
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        tabs: _navConfig!.tabs,
        currentIndex: navIndex,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
