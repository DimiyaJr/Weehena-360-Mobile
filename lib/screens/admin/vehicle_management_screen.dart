import 'package:flutter/material.dart';

import '../../models/vehicle_model.dart';
import '../../services/mock_data_service.dart';

class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});

  @override
  State<VehicleManagementScreen> createState() => _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  List<VehicleModel> _vehicles = [];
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
      _vehicles = mock.vehicles;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () {}),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _vehicles.length,
              itemBuilder: (_, i) {
                final v = _vehicles[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_shipping),
                    title: Text(v.number),
                    subtitle: Text(v.driverName ?? 'No driver assigned'),
                    trailing: Switch(value: v.isActive, onChanged: (_) {}),
                  ),
                );
              },
            ),
    );
  }
}
