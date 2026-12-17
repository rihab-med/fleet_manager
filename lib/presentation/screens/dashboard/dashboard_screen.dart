import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fleet_manager/data/database/app_database.dart';
import 'package:fleet_manager/data/repositories/fuel_repository.dart';
import 'package:fleet_manager/data/repositories/vehicle_repository.dart';
import 'package:fleet_manager/presentation/widgets/alerts_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreamBuilder<List<Vehicle>>(
              stream: VehicleRepository(db).watchAll(),
              builder: (context, vSnap) {
                final vehicles = vSnap.data ?? [];
                final available =
                    vehicles.where((v) => v.status == 'disponible').length;
                final inService =
                    vehicles.where((v) => v.status == 'en service').length;

                return StreamBuilder<List<FuelLog>>(
                  stream: FuelRepository(db).watchAll(),
                  builder: (context, fSnap) {
                    final now = DateTime.now();
                    final monthCost = (fSnap.data ?? [])
                        .where((l) =>
                            l.date.year == now.year && l.date.month == now.month)
                        .fold<double>(0, (s, l) => s + l.cost);

                    return GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _StatCard(
                          icon: Icons.directions_car,
                          label: 'Véhicules',
                          value: '${vehicles.length}',
                        ),
                        _StatCard(
                          icon: Icons.check_circle,
                          label: 'Disponibles',
                          value: '$available',
                        ),
                        _StatCard(
                          icon: Icons.person,
                          label: 'En service',
                          value: '$inService',
                        ),
                        _StatCard(
                          icon: Icons.local_gas_station,
                          label: 'Carburant du mois',
                          value: '${monthCost.toStringAsFixed(0)} MAD',
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            const Expanded(child: AlertsSection()),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}
