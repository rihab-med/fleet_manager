import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/driver_repository.dart';

class DriverFormScreen extends StatefulWidget {
  final Driver? driver;
  const DriverFormScreen({super.key, this.driver});

  @override
  State<DriverFormScreen> createState() => _DriverFormScreenState();
}

class _DriverFormScreenState extends State<DriverFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _license;

  @override
  void initState() {
    super.initState();
    final d = widget.driver;
    _name = TextEditingController(text: d?.name ?? '');
    _phone = TextEditingController(text: d?.phone ?? '');
    _license = TextEditingController(text: d?.licenseNumber ?? '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = DriverRepository(context.read<AppDatabase>());
    final phone = _phone.text.trim().isEmpty ? null : _phone.text.trim();
    final license = _license.text.trim().isEmpty ? null : _license.text.trim();
    final d = widget.driver;
    if (d == null) {
      await repo.add(name: _name.text.trim(), phone: phone, licenseNumber: license);
    } else {
      await repo.update(d.copyWith(
        name: _name.text.trim(),
        phone: Value(phone),
        licenseNumber: Value(license),
      ));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.driver != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Modifier le conducteur' : 'Nouveau conducteur'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
            ),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
              keyboardType: TextInputType.phone,
            ),
            TextFormField(
              controller: _license,
              decoration: const InputDecoration(labelText: 'N° de permis'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}