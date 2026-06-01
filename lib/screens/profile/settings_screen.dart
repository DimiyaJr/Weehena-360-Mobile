import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme'),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          SwitchListTile(
            title: const Text('Offline Mode'),
            subtitle: const Text('Prefer cached data when offline'),
            value: settings.offlineMode,
            onChanged: settings.setOfflineMode,
          ),
          SwitchListTile(
            title: const Text('Notifications'),
            subtitle: const Text('Low stock and order alerts'),
            value: settings.notificationsEnabled,
            onChanged: settings.setNotifications,
          ),
          ListTile(
            leading: Icon(
              settings.isOnline ? Icons.wifi : Icons.wifi_off,
              color: settings.isOnline ? Colors.green : Colors.grey,
            ),
            title: const Text('Connection Status'),
            subtitle: Text(settings.isOnline ? 'Online' : 'Offline'),
          ),
        ],
      ),
    );
  }
}
