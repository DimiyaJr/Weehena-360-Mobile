import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/settings_provider.dart';
import '../services/network_service.dart';
import '../services/sync_service.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<SettingsProvider>().isOnline;
    if (online && NetworkService.isOnline) return const SizedBox.shrink();

    return Material(
      color: AppTheme.warning.withValues(alpha: 0.15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.cloud_off, color: AppTheme.warning, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                SyncService.pendingCount() > 0
                    ? 'Offline — ${SyncService.pendingCount()} actions queued'
                    : 'You are offline. Showing cached data.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
