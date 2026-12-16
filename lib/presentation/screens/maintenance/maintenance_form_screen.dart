import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:fleet_manager/data/database/app_database.dart';
import 'package:fleet_manager/services/notification_service.dart';

class MaintenanceFormScreen extends StatefulWidget {
  const MaintenanceFormScreen({super.key});

  @override
  State<MaintenanceFormScreen> createState() => _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends State<MaintenanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _typeCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _mileageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  int? _vehicleId;
  DateTime _date = DateTime.now();
  DateTime? _nextDue;
  late final Future<List<Vehicle>> _vehicles;

  @override
  void initState() {
    super.initState();
    final db = context.read<AppDatabase>();
    _vehicles = db.select(db.vehicles).get();
  }

  @override
  void dispose() {
    _typeCtrl.dispose();
    _costCtrl.dispose();
    _mileageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<DateTime?> _pickDate(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final db = context.read<AppDatabase>();
    final notes = _notesCtrl.text.trim();

    final id = await db
        .into(db.maintenances)
        .insert(
          MaintenancesCompanion(
            vehicleId: Value(_vehicleId!),
            type: Value(_typeCtrl.text.trim()),
            date: Value(_date),
            cost: Value(
              double.tryParse(_costCtrl.text.replaceAll(',', '.')) ?? 0,
            ),
            mileageAtService: Value(int.parse(_mileageCtrl.text.trim())),
            nextDueDate: Value.absentIfNull(_nextDue),
            notes: Value.absentIfNull(notes.isEmpty ? null : notes),
          ),
        );

    if (_nextDue != null) {
      final v = await (db.select(
        db.vehicles,
      )..where((t) => t.id.equals(_vehicleId!))).getSingle();
      await NotificationService.instance.scheduleReminders(
        baseId: NotificationService.maintenanceBase + id * 10,
        title: 'Entretien à prévoir : ${_typeCtrl.text.trim()}',
        body:
            '${v.brand} ${v.model} (${v.plate}) : prévu le ${_fmt(_nextDue!)}',
        dueDate: _nextDue!,
      );
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvel entretien')),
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
                child: Text('Aucun véhicule. Ajoutez d\'abord un véhicule.'),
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
                TextFormField(
                  controller: _typeCtrl,
                  decoration: const InputDecoration(
                    labelText: "Type d'entretien (vidange, pneus...)",
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Date'),
                  subtitle: Text(_fmt(_date)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await _pickDate(_date);
                    if (d != null) setState(() => _date = d);
                  },
                ),
                TextFormField(
                  controller: _costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Coût'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    return double.tryParse(v.replaceAll(',', '.')) == null
                        ? 'Nombre invalide'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _mileageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Kilométrage (km)',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Champ obligatoire';
                    return int.tryParse(v.trim()) == null
                        ? 'Nombre invalide'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Prochaine échéance (facultatif)'),
                  subtitle: Text(
                    _nextDue == null ? 'Non définie' : _fmt(_nextDue!),
                  ),
                  trailing: const Icon(Icons.event),
                  onTap: () async {
                    final d = await _pickDate(_nextDue ?? _date);
                    if (d != null) setState(() => _nextDue = d);
                  },
                ),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (facultatif)',
                  ),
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
