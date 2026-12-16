import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fleet_manager/data/database/app_database.dart';
import 'package:fleet_manager/services/notification_service.dart';

class DocumentFormScreen extends StatefulWidget {
  const DocumentFormScreen({super.key});

  @override
  State<DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends State<DocumentFormScreen> {
  static const _types = [
    'Assurance',
    'Visite technique',
    'Carte grise',
    'Autre',
  ];

  final _formKey = GlobalKey<FormState>();
  int? _vehicleId;
  String? _type;
  DateTime _expiry = DateTime.now().add(const Duration(days: 365));
  late final Future<List<Vehicle>> _vehicles;

  @override
  void initState() {
    super.initState();
    final db = context.read<AppDatabase>();
    _vehicles = db.select(db.vehicles).get();
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final db = context.read<AppDatabase>();
    final id = await db
        .into(db.vehicleDocuments)
        .insert(
          VehicleDocumentsCompanion(
            vehicleId: Value(_vehicleId!),
            type: Value(_type!),
            expiryDate: Value(_expiry),
          ),
        );
    final v = await (db.select(
      db.vehicles,
    )..where((t) => t.id.equals(_vehicleId!))).getSingle();
    await NotificationService.instance.scheduleReminders(
      baseId: NotificationService.documentBase + id * 10,
      title: '$_type à renouveler',
      body: '${v.brand} ${v.model} (${v.plate}) : expire le ${_fmt(_expiry)}',
      dueDate: _expiry,
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau document')),
      body: FutureBuilder<List<Vehicle>>(
        future: _vehicles,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final vehicles = snapshot.data!;
          if (vehicles.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text("Aucun véhicule. Ajoutez d'abord un véhicule."),
              ),
            );
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Véhicule'),
                  items: [
                    for (final v in vehicles)
                      DropdownMenuItem(
                        value: v.id,
                        child: Text(
                          '${v.brand} ${v.model} (${v.plate})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _vehicleId = v),
                  validator: (v) => v == null ? 'Choisissez un véhicule' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Type de document',
                  ),
                  items: [
                    for (final t in _types)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() => _type = v),
                  validator: (v) => v == null ? 'Choisissez un type' : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Date d'expiration"),
                  subtitle: Text(_fmt(_expiry)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _expiry,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _expiry = d);
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
