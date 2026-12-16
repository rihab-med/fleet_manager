import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fleet_manager/data/database/app_database.dart';
import 'package:fleet_manager/presentation/screens/maintenance/maintenance_form_screen.dart';
import 'package:fleet_manager/services/notification_service.dart';

class MaintenanceListScreen extends StatelessWidget {
  const MaintenanceListScreen({super.key});

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _confirmDelete(
    BuildContext context,
    AppDatabase db,
    int id,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cet entretien ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await NotificationService.instance.cancelReminders(
        NotificationService.maintenanceBase + id * 10,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final query = db.select(db.maintenances).join([
      innerJoin(
        db.vehicles,
        db.vehicles.id.equalsExp(db.maintenances.vehicleId),
      ),
    ])..orderBy([OrderingTerm.desc(db.maintenances.date)]);

    return Scaffold(
      appBar: AppBar(title: const Text('Entretiens')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MaintenanceFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<TypedResult>>(
        stream: query.watch(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!;
          if (rows.isEmpty) {
            return const Center(
              child: Text('Aucun entretien. Appuyez sur + pour en ajouter.'),
            );
          }
          return ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final m = rows[i].readTable(db.maintenances);
              final v = rows[i].readTable(db.vehicles);
              return ListTile(
                leading: const Icon(Icons.build),
                title: Text(m.type),
                subtitle: Text(
                  '${v.brand} ${v.model} (${v.plate})\n'
                  '${_fmt(m.date)} • ${m.cost.toStringAsFixed(2)}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, db, m.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
