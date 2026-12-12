import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/vehicle_repository.dart';
import 'vehicle_form_screen.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = VehicleRepository(context.read<AppDatabase>());

    return Scaffold(
      appBar: AppBar(title: const Text('Véhicules')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VehicleFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Vehicle>>(
        stream: repo.watchAll(),
        builder: (context, snapshot) {
          final vehicles = snapshot.data ?? [];
          if (vehicles.isEmpty) {
            return const Center(child: Text('Aucun véhicule. Appuie sur +'));
          }
          return ListView.builder(
            itemCount: vehicles.length,
            itemBuilder: (context, i) {
              final v = vehicles[i];
              return ListTile(
                leading: const Icon(Icons.directions_car),
                                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VehicleFormScreen(vehicle: v),
                  ),
                ),
                title: Text('${v.brand} ${v.model} (${v.year})'),
                subtitle: Text('${v.plate} • ${v.mileage} km • ${v.status}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => repo.delete(v.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}