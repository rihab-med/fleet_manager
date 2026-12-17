// Données d'une alerte à afficher (icône, titre, véhicule, date, libellé)

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fleet_manager/data/database/app_database.dart';

// Section "Alertes" du tableau de bord : documents et entretiens à échéance proche ou dépassée
class _Alert {
  _Alert(this.icon, this.title, this.vehicle, this.date, this.label);
  final IconData icon;
  final String title;
  final Vehicle vehicle;
  final DateTime date;
  final String label;
}

class AlertsSection extends StatelessWidget {
  const AlertsSection({super.key});

  static const int _windowDays = 30;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  (Color, String) _status(DateTime due) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(due.year, due.month, due.day);
    final days = end.difference(today).inDays;
    if (days < 0) return (Colors.red, 'Dépassé');
    if (days == 0) return (Colors.orange, "Aujourd'hui");
    return (Colors.orange, 'Dans $days j');
  }

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final limit = DateTime.now().add(const Duration(days: _windowDays));

    final docsQuery = db.select(db.vehicleDocuments).join([
      innerJoin(
        db.vehicles,
        db.vehicles.id.equalsExp(db.vehicleDocuments.vehicleId),
      ),
    ]);
    final maintQuery = db.select(db.maintenances).join([
      innerJoin(
        db.vehicles,
        db.vehicles.id.equalsExp(db.maintenances.vehicleId),
      ),
    ]);
    // On regroupe documents et entretiens dans une même liste, triée par date
    return StreamBuilder<List<TypedResult>>(
      stream: docsQuery.watch(),
      builder: (context, docSnap) => StreamBuilder<List<TypedResult>>(
        stream: maintQuery.watch(),
        builder: (context, maintSnap) {
          final items = <_Alert>[];

          for (final r in docSnap.data ?? const <TypedResult>[]) {
            final d = r.readTable(db.vehicleDocuments);
            if (d.expiryDate.isAfter(limit)) continue;
            items.add(
              _Alert(
                Icons.description,
                d.type,
                r.readTable(db.vehicles),
                d.expiryDate,
                'Expire le',
              ),
            );
          }
          for (final r in maintSnap.data ?? const <TypedResult>[]) {
            final m = r.readTable(db.maintenances);
            final due = m.nextDueDate;
            if (due == null || due.isAfter(limit)) continue;
            items.add(
              _Alert(
                Icons.build,
                m.type,
                r.readTable(db.vehicles),
                due,
                'Prévu le',
              ),
            );
          }
          items.sort((a, b) => a.date.compareTo(b.date));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Alertes', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.check_circle, color: Colors.green),
                    title: Text('Aucune alerte'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (final a in items)
                        ListTile(
                          leading: Icon(a.icon, color: _status(a.date).$1),
                          title: Text(a.title),
                          subtitle: Text(
                            '${a.vehicle.brand} ${a.vehicle.model} (${a.vehicle.plate})\n'
                            '${a.label} ${_fmt(a.date)} • ${_status(a.date).$2}',
                          ),
                          isThreeLine: true,
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
