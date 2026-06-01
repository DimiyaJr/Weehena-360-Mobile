import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/on_demand_provider.dart';
import 'providers/order_provider.dart';
import 'providers/report_provider.dart';
import 'providers/settings_provider.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/connectivity_service.dart';
import 'services/customer_service.dart';
import 'services/inventory_service.dart';
import 'services/on_demand_service.dart';
import 'services/order_service.dart';
import 'services/report_service.dart';
import 'services/storage_service.dart';

class WeehenaFarmsApp extends StatelessWidget {
  const WeehenaFarmsApp({
    super.key,
    required this.storageService,
    required this.connectivityService,
  });

  final StorageService storageService;
  final ConnectivityService connectivityService;

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService(
      storage: storageService,
      connectivity: connectivityService,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: AuthService(
              api: apiService,
              storage: storageService,
            ),
          )..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderProvider(
            orderService: OrderService(api: apiService),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(
            inventoryService: InventoryService(api: apiService),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CustomerProvider(
            customerService: CustomerService(api: apiService),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportProvider(
            reportService: ReportService(api: apiService),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => OnDemandProvider(
            service: OnDemandService(api: apiService),
          ),
        ),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(
            storage: storageService,
            connectivity: connectivityService,
          )..init(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
