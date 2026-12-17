import 'package:flutter/material.dart';
import 'package:fleet_manager/presentation/widgets/alerts_section.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: const Padding(padding: EdgeInsets.all(16), child: AlertsSection()),
    );
  }
}
