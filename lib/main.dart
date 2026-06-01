import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'services/connectivity_service.dart';
import 'services/mock_data_service.dart';
import 'services/network_service.dart';
import 'services/storage_service.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  final storageService = StorageService();
  await storageService.init();

  final connectivityService = ConnectivityService();
  await connectivityService.init();
  await NetworkService.init(connectivityService);
  await SyncService.init(storageService);

  if (AppConfig.useMockData) {
    MockDataService.instance.init();
  }

  runApp(
    WeehenaFarmsApp(
      storageService: storageService,
      connectivityService: connectivityService,
    ),
  );
}
