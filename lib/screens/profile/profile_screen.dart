import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/sync_service.dart';
import '../../utils/role_permissions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final role = user?.role ?? '';
    final notifications = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: Text('Not signed in'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text('@${user.username}'),
                        const SizedBox(height: 8),
                        Chip(label: Text(user.role)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(user.email),
                      ),
                      if (user.phone != null)
                        ListTile(
                          leading: const Icon(Icons.phone_outlined),
                          title: const Text('Phone'),
                          subtitle: Text(user.phone!),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: const Text('Change Password'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.changePassword),
                      ),
                      ListTile(
                        leading: const Icon(Icons.settings_outlined),
                        title: const Text('Settings'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.settings),
                      ),
                      ListTile(
                        leading: Badge(
                          label: Text('${notifications.unreadCount}'),
                          isLabelVisible: notifications.unreadCount > 0,
                          child: const Icon(Icons.notifications_outlined),
                        ),
                        title: const Text('Notifications'),
                        onTap: () {
                          notifications.markAllRead();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('All notifications marked read')),
                          );
                        },
                      ),
                      if (RolePermissions.canViewTaxInvoices(role))
                        ListTile(
                          leading: const Icon(Icons.receipt_long),
                          title: const Text('My Tax Invoices'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.myTaxInvoices,
                          ),
                        ),
                      ListTile(
                        leading: const Icon(Icons.sync),
                        title: const Text('Sync Data'),
                        onTap: () async {
                          final n = await SyncService.syncPending();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Synced $n queued actions')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                if (RolePermissions.canManageUsers(role) ||
                    RolePermissions.canManageSystemSettings(role)) ...[
                  const SizedBox(height: 8),
                  Text('Administration', style: Theme.of(context).textTheme.titleSmall),
                  Card(
                    child: Column(
                      children: [
                        if (RolePermissions.canManageUsers(role))
                          ListTile(
                            leading: const Icon(Icons.people),
                            title: const Text('User Management'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.userManagement,
                            ),
                          ),
                        ListTile(
                          leading: const Icon(Icons.local_shipping),
                          title: const Text('Vehicle Management'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.vehicleManagement,
                          ),
                        ),
                        if (RolePermissions.canManageSystemSettings(role))
                          ListTile(
                            leading: const Icon(Icons.tune),
                            title: const Text('System Settings'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.systemSettings,
                            ),
                          ),
                        ListTile(
                          leading: const Icon(Icons.lock_reset),
                          title: const Text('Password Reset Requests'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.passwordResetRequests,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'v1.0.0 • ${context.watch<SettingsProvider>().isOnline ? 'Online' : 'Offline'}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () async {
                    await auth.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.login,
                        (_) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text(
                    'Sign Out',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
    );
  }
}
