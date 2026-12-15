import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/driver_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';
import '../drivers/driver_list_screen.dart';
import 'vehicle_form_screen.dart';
import '../fuel/fuel_screen.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final repo = VehicleRepository(db);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Véhicules'),
        actions: [
          IconButton(
            icon: const Icon(Icons.badge),
            tooltip: 'Conducteurs',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DriverListScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VehicleFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Driver>>(
        stream: DriverRepository(db).watchAll(),
        builder: (context, driverSnap) {
          final names = {
            for (final d in driverSnap.data ?? <Driver>[]) d.id: d.name,
          };
          return StreamBuilder<List<Vehicle>>(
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
                  final driver =
                      v.driverId == null ? 'Aucun' : (names[v.driverId] ?? '-');
                  return ListTile(
                    leading: const Icon(Icons.directions_car),
                    title: Text('${v.brand} ${v.model} (${v.year})'),
                    subtitle: Text(
                      '${v.plate} • ${v.mileage} km • ${v.status}\nConducteur : $driver',
                    ),
                    isThreeLine: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VehicleFormScreen(vehicle: v),
                      ),
                    ),
                                        trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.local_gas_station),
                          tooltip: 'Carburant',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FuelScreen(vehicle: v),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => repo.delete(v.id),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}