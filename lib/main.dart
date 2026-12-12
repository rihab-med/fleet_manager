import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/database/app_database.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';
import 'presentation/screens/documents/document_list_screen.dart';
import 'presentation/screens/maintenance/maintenance_list_screen.dart';
import 'presentation/screens/vehicules/vehicle_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    Provider<AppDatabase>(
      create: (_) => AppDatabase(),
      dispose: (_, db) => db.close(),
      child: const FleetApp(),
    ),
  );
}

class FleetApp extends StatelessWidget {
  const FleetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion de parc automobile',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = <Widget>[
    DashboardScreen(),
    VehicleListScreen(),
    MaintenanceListScreen(),
    DocumentListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.directions_car), label: 'Véhicules'),
          NavigationDestination(icon: Icon(Icons.build), label: 'Entretiens'),
          NavigationDestination(icon: Icon(Icons.description), label: 'Documents'),
        ],
      ),
    );
  }
}