import 'package:flutter/material.dart';

import '../../models/admin_models.dart';
import '../../services/mock_data_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<AdminUserModel> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mock = MockDataService.instance..init();
    await mock.simulateDelay();
    setState(() {
      _users = mock.adminUsers;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _users.length,
                itemBuilder: (_, i) {
                  final u = _users[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text(u.name[0])),
                      title: Text(u.name),
                      subtitle: Text('${u.username} • ${u.role}'),
                      trailing: Icon(
                        u.isActive ? Icons.check_circle : Icons.cancel,
                        color: u.isActive ? Colors.green : Colors.grey,
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
