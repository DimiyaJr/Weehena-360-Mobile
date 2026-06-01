import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';

class SystemSettingsScreen extends StatelessWidget {
  const SystemSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('System Settings')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('Company Name'),
            subtitle: Text('Weehena Farms Pvt Ltd'),
          ),
          const ListTile(
            title: Text('VAT Rate'),
            subtitle: Text('18%'),
          ),
          SwitchListTile(
            title: const Text('Require Security Check'),
            value: true,
            onChanged: (_) {},
          ),
          SwitchListTile(
            title: const Text('Allow Offline Mode'),
            value: settings.offlineMode,
            onChanged: settings.setOfflineMode,
          ),
          ListTile(
            title: const Text('Clear API Cache'),
            trailing: const Icon(Icons.delete_outline),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared')),
              );
            },
          ),
        ],
      ),
    );
  }
}
