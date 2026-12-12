import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/vehicle_repository.dart';

class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plate = TextEditingController();
  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _mileage = TextEditingController(text: '0');

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = VehicleRepository(context.read<AppDatabase>());
    try {
      await repo.add(
        plate: _plate.text.trim(),
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        year: int.parse(_year.text),
        mileage: int.parse(_mileage.text),
      );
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
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau véhicule')),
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
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}