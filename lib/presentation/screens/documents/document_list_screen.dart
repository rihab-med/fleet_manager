import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fleet_manager/data/database/app_database.dart';
import 'package:fleet_manager/presentation/screens/documents/document_form_screen.dart';
import 'package:fleet_manager/services/notification_service.dart';

class DocumentListScreen extends StatelessWidget {
  const DocumentListScreen({super.key});

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  (Color, String) _status(DateTime expiry) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(expiry.year, expiry.month, expiry.day);
    final days = end.difference(today).inDays;
    if (days < 0) return (Colors.red, 'Expiré');
    if (days <= 30) return (Colors.orange, 'Expire dans $days j');
    return (Colors.green, 'Valide');
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppDatabase db,
    int id,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce document ?'),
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
      await (db.delete(
        db.vehicleDocuments,
      )..where((t) => t.id.equals(id))).go();
      await NotificationService.instance.cancelReminders(
        NotificationService.documentBase + id * 10,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final query = db.select(db.vehicleDocuments).join([
      innerJoin(
        db.vehicles,
        db.vehicles.id.equalsExp(db.vehicleDocuments.vehicleId),
      ),
    ])..orderBy([OrderingTerm.asc(db.vehicleDocuments.expiryDate)]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () => NotificationService.instance.showTest(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DocumentFormScreen()),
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
              child: Text('Aucun document. Appuyez sur + pour en ajouter.'),
            );
          }
          return ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final d = rows[i].readTable(db.vehicleDocuments);
              final v = rows[i].readTable(db.vehicles);
              final (color, label) = _status(d.expiryDate);
              return ListTile(
                leading: Icon(Icons.description, color: color),
                title: Text(d.type),
                subtitle: Text(
                  '${v.brand} ${v.model} (${v.plate})\n'
                  'Expire le ${_fmt(d.expiryDate)} • $label',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, db, d.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
