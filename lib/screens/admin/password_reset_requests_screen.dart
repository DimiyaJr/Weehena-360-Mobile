import 'package:flutter/material.dart';

import '../../models/admin_models.dart';
import '../../services/mock_data_service.dart';
import '../../utils/formatters.dart';

class PasswordResetRequestsScreen extends StatefulWidget {
  const PasswordResetRequestsScreen({super.key});

  @override
  State<PasswordResetRequestsScreen> createState() =>
      _PasswordResetRequestsScreenState();
}

class _PasswordResetRequestsScreenState extends State<PasswordResetRequestsScreen> {
  List<PasswordResetRequestModel> _requests = [];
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
      _requests = mock.passwordResetRequests;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Password Reset Requests')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _requests.length,
              itemBuilder: (_, i) {
                final r = _requests[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(r.username),
                    subtitle: Text('${r.email}\n${AppFormatters.dateTime(r.requestedAt)}'),
                    isThreeLine: true,
                    trailing: Chip(label: Text(r.status)),
                  ),
                );
              },
            ),
    );
  }
}
