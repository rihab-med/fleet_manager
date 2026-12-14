import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/driver_repository.dart';
import 'driver_form_screen.dart';

class DriverListScreen extends StatelessWidget {
  const DriverListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = DriverRepository(context.read<AppDatabase>());

    return Scaffold(
      appBar: AppBar(title: const Text('Conducteurs')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DriverFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Driver>>(
        stream: repo.watchAll(),
        builder: (context, snapshot) {
          final drivers = snapshot.data ?? [];
          if (drivers.isEmpty) {
            return const Center(child: Text('Aucun conducteur. Appuie sur +'));
          }
          return ListView.builder(
            itemCount: drivers.length,
            itemBuilder: (context, i) {
              final d = drivers[i];
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(d.name),
                subtitle: Text('${d.phone ?? '-'} • Permis : ${d.licenseNumber ?? '-'}'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => DriverFormScreen(driver: d)),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    try {
                      await repo.delete(d.id);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Ce conducteur est affecté à un véhicule'),
                          ),
                        );
                      }
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}