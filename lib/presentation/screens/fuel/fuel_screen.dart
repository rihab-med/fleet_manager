import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/fuel_repository.dart';

class FuelScreen extends StatelessWidget {
  final Vehicle vehicle;
  const FuelScreen({super.key, required this.vehicle});

  double? _parse(String? v) => double.tryParse((v ?? '').replaceAll(',', '.'));

  Future<void> _addDialog(BuildContext context, FuelRepository repo) async {
    final liters = TextEditingController();
    final cost = TextEditingController();
    final mileage = TextEditingController(text: vehicle.mileage.toString());
    final formKey = GlobalKey<FormState>();

    String? numberValidator(String? v) =>
        _parse(v) == null ? 'Nombre invalide' : null;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouveau plein'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: liters,
                decoration: const InputDecoration(labelText: 'Litres'),
                keyboardType: TextInputType.number,
                validator: numberValidator,
              ),
              TextFormField(
                controller: cost,
                decoration: const InputDecoration(labelText: 'Coût (MAD)'),
                keyboardType: TextInputType.number,
                validator: numberValidator,
              ),
              TextFormField(
                controller: mileage,
                decoration: const InputDecoration(labelText: 'Kilométrage'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await repo.add(
                vehicleId: vehicle.id,
                date: DateTime.now(),
                liters: _parse(liters.text)!,
                cost: _parse(cost.text)!,
                mileage: int.tryParse(mileage.text),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = FuelRepository(context.read<AppDatabase>());
    final fmt = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: Text('Carburant - ${vehicle.plate}')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addDialog(context, repo),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<FuelLog>>(
        stream: repo.watchForVehicle(vehicle.id),
        builder: (context, snapshot) {
          final logs = snapshot.data ?? [];
          if (logs.isEmpty) {
            return const Center(child: Text('Aucun plein. Appuie sur +'));
          }
          final totalLiters = logs.fold<double>(0, (s, l) => s + l.liters);
          final totalCost = logs.fold<double>(0, (s, l) => s + l.cost);
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('${totalLiters.toStringAsFixed(1)} L'),
                      Text('${totalCost.toStringAsFixed(2)} MAD'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, i) {
                    final l = logs[i];
                    return ListTile(
                      leading: const Icon(Icons.local_gas_station),
                      title: Text(
                        '${l.liters.toStringAsFixed(1)} L • ${l.cost.toStringAsFixed(2)} MAD',
                      ),
                      subtitle: Text(
                        '${fmt.format(l.date)}${l.mileage != null ? ' • ${l.mileage} km' : ''}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => repo.delete(l.id),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}