import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/vehicle_repository.dart';
import 'package:drift/drift.dart' show Value;
import '../../../data/repositories/driver_repository.dart';

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle; // null = ajout, sinon modification
  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plate;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _mileage;
  int? _driverId;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _plate = TextEditingController(text: v?.plate ?? '');
    _brand = TextEditingController(text: v?.brand ?? '');
    _model = TextEditingController(text: v?.model ?? '');
    _year = TextEditingController(text: v?.year.toString() ?? '');
    _mileage = TextEditingController(text: v?.mileage.toString() ?? '0');
        _driverId = v?.driverId;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = VehicleRepository(context.read<AppDatabase>());
    try {
      final v = widget.vehicle;
      if (v == null) {
        await repo.add(
          plate: _plate.text.trim(),
          brand: _brand.text.trim(),
          model: _model.text.trim(),
          year: int.parse(_year.text),
          mileage: int.parse(_mileage.text),
          driverId: _driverId,
        );
      } else {
        await repo.update(v.copyWith(
          plate: _plate.text.trim(),
          brand: _brand.text.trim(),
          model: _model.text.trim(),
          year: int.parse(_year.text),
          mileage: int.parse(_mileage.text),
          driverId: Value(_driverId),
        ));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cette immatriculation existe déjà')),
        );
      }
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

  String? _number(String? v) =>
      int.tryParse(v ?? '') == null ? 'Nombre invalide' : null;

  @override
  Widget build(BuildContext context) {
    final editing = widget.vehicle != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Modifier le véhicule' : 'Nouveau véhicule'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _plate,
              decoration: const InputDecoration(labelText: 'Immatriculation'),
              validator: _required,
            ),
            TextFormField(
              controller: _brand,
              decoration: const InputDecoration(labelText: 'Marque'),
              validator: _required,
            ),
            TextFormField(
              controller: _model,
              decoration: const InputDecoration(labelText: 'Modèle'),
              validator: _required,
            ),
            TextFormField(
              controller: _year,
              decoration: const InputDecoration(labelText: 'Année'),
              keyboardType: TextInputType.number,
              validator: _number,
            ),
            TextFormField(
              controller: _mileage,
              decoration: const InputDecoration(labelText: 'Kilométrage'),
              keyboardType: TextInputType.number,
              validator: _number,
            ),
                        const SizedBox(height: 16),
            StreamBuilder<List<Driver>>(
              stream: DriverRepository(context.read<AppDatabase>()).watchAll(),
              builder: (context, snapshot) {
                final drivers = snapshot.data ?? [];
                return DropdownButtonFormField<int?>(
                  initialValue: _driverId,
                  decoration: const InputDecoration(labelText: 'Conducteur'),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Aucun'),
                    ),
                    ...drivers.map((d) => DropdownMenuItem<int?>(
                          value: d.id,
                          child: Text(d.name),
                        )),
                  ],
                  onChanged: (value) => setState(() => _driverId = value),
                );
              },
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}